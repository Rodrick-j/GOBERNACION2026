'use client'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import { useState, ReactNode } from 'react'

export default function Providers({ children }: { children: ReactNode }) {
  const [queryClient] = useState(() => new QueryClient({
    defaultOptions: {
      queries: {
        staleTime: 1000 * 60 * 5, // 5 minutos de "vanguardia" antes de re-refrescar
        gcTime: 1000 * 60 * 30, // 30 minutos de caché en memoria
        retry: 1, // Un solo reintento si falla (Supabase suele ser rápido)
        refetchOnWindowFocus: false, // Evitar re-refrescado molesto al cambiar de pestaña
      },
    },
  }))

  return (
    <QueryClientProvider client={queryClient}>
      {children}
    </QueryClientProvider>
  )
}
