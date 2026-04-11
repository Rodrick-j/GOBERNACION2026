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
          // Optimization: single tab instance for locks if needed, 
          // but defaults usually work if initialization is stable.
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

    await supabase.from('auditoria_log').insert({
      usuario_id: user.id,
      operacion,
      tabla,
      registro_id: registro_id.toString(),
      datos_antes: detalles.antes || null,
      datos_despues: detalles.despues || null,
    });
  } catch (err) {
    console.error('No se pudo registrar log de auditoría:', err);
  }
}

/**
 * Wrapper para mutaciones con lógica de reintentos mejorada.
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
      
      // Determine if it's a retryable network error
      const status = result.error?.status;
      
      // We only retry for 408 (Timeout), 502, 503, 504 or when status is missing entirely (network drop)
      const isNetworkError = !status || [408, 502, 503, 504].includes(status);
      
      // If NOT a network error (e.g. 400, 401, 403, 409), DO NOT RETRY
      if (!isNetworkError) {
        console.warn('PostgREST or Client Error (aborting retry):', result.error);
        break;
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
    if (lastError.code === '23505' || lastError.status === 409) {
      lastError.message = 'Ya existe un registro con estos datos (CI o Mesa ocupada).';
    } else if (lastError.message === 'Failed to fetch' || !lastError.status) {
      lastError.message = 'Sin conexión o el servidor no responde.';
    }
  }

  return { data: null, error: lastError };
}
