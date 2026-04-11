-- ============================================================
-- GOBERNACION 2026 — ACTIVACIÓN DE REALTIME PARA EL DASHBOARD
-- Habilitar notificaciones automáticas para conteo en vivo
-- ============================================================

-- 1. Crear la publicación 'supabase_realtime' si no existe
-- (Supabase la crea por defecto, pero esto asegura compatibilidad)
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
        CREATE PUBLICATION supabase_realtime;
    END IF;
EXCEPTION
    WHEN duplicate_object THEN NULL;
END $$;

-- 2. Agregar tablas críticas a la publicación de Tiempo Real
-- Esto permite que el dashboard reciba notificaciones WebSockets al instante.
ALTER PUBLICATION supabase_realtime ADD TABLE public.resultados_mesa;
ALTER PUBLICATION supabase_realtime ADD TABLE public.militantes;

-- 3. Nota: Las Vistas no se agregan a Realtime. 
-- El cliente escuchará los cambios en las tablas base para refrescar las vistas.
DO $$ BEGIN RAISE NOTICE '✅ Tiempo real activado para resultados_mesa y militantes.'; END $$;
