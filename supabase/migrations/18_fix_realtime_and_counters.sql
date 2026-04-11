-- ============================================================
-- GOBERNACION 2026 — AJUSTE DE IDENTIDAD DE RÉPLICA (REALTIME)
-- Garantizar que el flujo de datos para Realtime sea estable
-- ============================================================

-- 1. Establecer REPLICA IDENTITY FULL
-- Esto asegura que Supabase envíe los datos viejos y nuevos
-- ante cualquier cambio, disparando correctamente el WebSocket.
ALTER TABLE public.resultados_mesa REPLICA IDENTITY FULL;
ALTER TABLE public.militantes REPLICA IDENTITY FULL;

-- 2. Asegurar que las tablas estén en la publicación (re-afirmación)
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'resultados_mesa') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.resultados_mesa;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'militantes') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.militantes;
    END IF;
END $$;

DO $$ BEGIN RAISE NOTICE '✅ Replica Identity Full activada para resultados_mesa y militantes.'; END $$;
