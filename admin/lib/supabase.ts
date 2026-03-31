import { createBrowserClient } from '@supabase/ssr'

// Simple Global Cache for Instant Loading 
export const appCache: {
  user: any | null,
  userProfile: any | null,
  recintos: any[] | null,
  militantes: any[] | null,
  militantesStats: { total: number } | null,
  delegadosStats: any | null,
} = {
  user: null,
  userProfile: null,
  recintos: null,
  militantes: null,
  militantesStats: null,
  delegadosStats: null,
}

let client: ReturnType<typeof createBrowserClient> | null = null;

export const supabase = (() => {
  if (typeof window === 'undefined') return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  );
  
  if (!client) {
    client = createBrowserClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL!,
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
    );
  }
  return client;
})();

/**
 * Registra una acción en la tabla de auditoría.
 */
export async function logAuditAction(accion: string, tabla?: string, registro_id?: string, detalles?: any) {
  try {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;

    await supabase.from('logs_auditoria').insert({
      usuario_id: user.id,
      accion,
      tabla,
      registro_id,
      detalles: detalles || {},
    });
  } catch (err) {
    console.error('No se pudo registrar log de auditoría:', err);
  }
}

/**
 * Wrapper para mutaciones (insert/update/delete) que maneja reintentos básicos 
 * en caso de micro-cortes de internet.
 */
export async function safeMutation<T = any>(
  operation: () => Promise<{ data: T | null; error: any }>,
  retries = 3,
  delay = 1000
): Promise<{ data: T | null; error: any }> {
  let lastError: any = null;
  
  for (let i = 0; i < retries; i++) {
    try {
      const result = await operation();
      if (!result.error) return result;
      
      lastError = result.error;
      // Solo reintentamos si es error de red o timeout (502, 503, 504, 408, etc)
      const isNetworkError = !result.error.status || [408, 502, 503, 504].includes(result.error.status);
      if (!isNetworkError) break;

      console.warn(`Intento ${i + 1} fallido por red. Reintentando en ${delay}ms...`);
      await new Promise(res => setTimeout(res, delay));
      delay *= 2; // Backoff exponencial
    } catch (err) {
      lastError = err;
      // Logging the error for debugging
      console.error(`Error in safeMutation (attempt ${i + 1}):`, err);
      
      await new Promise(res => setTimeout(res, delay));
      delay *= 2;
    }
  }

  // Si llegamos aquí con un error, intentamos darle un mensaje legible
  if (lastError) {
    if (lastError.code === '23505') {
      lastError.message = 'Ya existe un registro con estos datos (CI o Código duplicado).';
    } else if (lastError.code === '42P01') {
      lastError.message = 'Error de configuración: Tabla no encontrada.';
    } else if (lastError.message === 'Failed to fetch') {
      lastError.message = 'No hay conexión a internet.';
    }
  }

  return { data: null, error: lastError };
}
