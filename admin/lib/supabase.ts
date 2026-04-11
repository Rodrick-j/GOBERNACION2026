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

// Singleton for Supabase Client to avoid "Lock not released" in Dev (HMR)
let client: ReturnType<typeof createBrowserClient> | null = null;

export const supabase = (() => {
  if (typeof window === 'undefined') return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
  );
  
  if (!client) {
    client = createBrowserClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL!,
      process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
      {
        auth: {
          persistSession: true,
          autoRefreshToken: true,
          detectSessionInUrl: true,
          storageKey: 'jacha-jakisa-auth-v1', // Key única para evitar colisiones de Lock
          flowType: 'pkce'
        }
      }
    );
  }
  return client;
})();

/**
 * Registra una acción en la tabla de auditoría.
 */
export async function logAuditAction(operacion: 'INSERT' | 'UPDATE' | 'DELETE', tabla: string, registro_id: string, detalles: { antes?: any, despues?: any } = {}) {
  try {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;

    await supabase.from('logs_auditoria').insert({
      usuario_id: user.id,
      accion: operacion,
      tabla,
      registro_id: registro_id.toString(),
      detalles: { 
        antes: detalles.antes || null, 
        despues: detalles.despues || null 
      },
    });
  } catch (err) {
    console.error('No se pudo registrar log de auditoría:', err);
  }
}

/**
 * Wrapper para mutaciones con lógica de reintentos mejorada.
 */
export async function safeMutation<T = any>(
  operation: () => Promise<{ data: T | null; error: any; status?: number }>,
  retries = 3,
  delay = 1000
): Promise<{ data: T | null; error: any; status?: number }> {
  let lastError: any = null;
  
  for (let i = 0; i < retries; i++) {
    try {
      const result = await operation();
      if (!result.error) return result;
      
      lastError = result.error;
      const status = result.status || result.error?.status;
      
      // Determine if it's a retryable network error
      const isNetworkError = !status || [408, 502, 503, 504].includes(status) || result.error?.message === 'Failed to fetch';
      
      // If NOT a network error (e.g. 400, 401, 403, 409), DO NOT RETRY
      if (!isNetworkError) {
        console.warn('PostgREST or Client Error (aborting retry):', result.error);
        return { data: null, error: result.error, status };
      }

      console.warn(`Intento ${i + 1} fallido (${status || 'red'}). Reintentando en ${delay}ms...`);
      await new Promise(res => setTimeout(res, delay));
      delay *= 2; 
    } catch (err) {
      lastError = err;
      console.error(`Error in safeMutation (attempt ${i + 1}):`, err);
      await new Promise(res => setTimeout(res, delay));
      delay *= 2;
    }
  }

  if (lastError) {
    const status = lastError.status;
    if (lastError.code === '23505' || status === 409) {
      lastError.message = 'Ya existe un registro con estos datos (CI o Mesa ocupada).';
    } else if (status === 400) {
      lastError.message = `Error de validación (400): ${lastError.message || 'Datos no válidos'}`;
    } else if (lastError.message === 'Failed to fetch' || !status) {
      lastError.message = 'Sin conexión o el servidor no responde.';
    }
  }

  return { data: null, error: lastError, status: lastError?.status };
}
