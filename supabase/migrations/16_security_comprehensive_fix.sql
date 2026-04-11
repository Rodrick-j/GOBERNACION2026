-- ============================================================
-- GOBERNACION 2026 — ASEGURAMIENTO INTEGRAL DE SEGURIDAD
-- Eliminación de vulnerabilidades detectadas por Supabase Advisor
-- ============================================================

-- 1. Habilitación Universal de RLS
-- Este script recorre todas las tablas en el esquema 'public' y activa RLS
-- si aún no está activado, garantizando que ninguna tabla quede abierta.
DO $$ 
DECLARE 
    r RECORD;
BEGIN
    FOR r IN (
        SELECT tablename 
        FROM pg_tables 
        WHERE schemaname = 'public'
        AND tablename NOT IN ('spatial_ref_sys', 'geography_columns', 'geometry_columns')
    ) LOOP
        EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', r.tablename);
    END LOOP;
END $$;

-- 2. Corrección de Vulnerabilidad Crítica en 'resultados_mesa'
-- El Supabase Advisor detecta que cualquier usuario con la URL puede insertar.
-- Restringimos la política de "Prueba Masiva" para que SOLO usuarios 
-- autenticados puedan insertar, protegiendo contra bots o accesos externos.

DROP POLICY IF EXISTS "testing_anon_results_insert" ON public.resultados_mesa;

-- Si aún se requiere modo de prueba, restringirlo al menos a usuarios logueados
-- o eliminarlo completamente si ya se validó la carga masiva.
CREATE POLICY "testing_authenticated_results_insert" ON public.resultados_mesa 
    FOR INSERT 
    TO authenticated 
    WITH CHECK (true);

-- 3. Asegurar Tablas de Referencia y Geográficas
-- Garantizamos que todas tengan al menos la política de lectura para logueados.
DO $$ 
DECLARE 
    target_table TEXT;
    table_list TEXT[] := ARRAY[
        'departamentos', 'provincias', 'municipios', 'zonas', 
        'recintos', 'mesas', 'roles', 'elecciones', 
        'circunscripciones', 'municipio_circunscripcion'
    ];
BEGIN
    FOREACH target_table IN ARRAY table_list LOOP
        -- Intentamos crear la política de lectura si no existe
        EXECUTE format('
            DO $inner$ 
            BEGIN 
                IF NOT EXISTS (
                    SELECT 1 FROM pg_policies 
                    WHERE tablename = %L AND policyname = %L
                ) THEN
                    CREATE POLICY %I ON public.%I FOR SELECT USING (auth.role() = %L);
                END IF;
            END $inner$', 
            target_table, 'read_all_authenticated_' || target_table, 
            'read_all_authenticated_' || target_table, target_table, 'authenticated'
        );
    END LOOP;
END $$;

-- 4. Protección de Tablas Obsoletas o de Auditoría
-- La tabla renombrada '_auditoria_log_obsoleta' debe estar sellada.
ALTER TABLE IF EXISTS public._auditoria_log_obsoleta ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "allow_any_on_obsolete" ON public._auditoria_log_obsoleta;
-- Al no tener políticas activas pero tener RLS, queda inaccesible para todos.

-- 5. Verificación Final de Auditoría
-- Asegurar que la nueva tabla de logs tenga RLS activo (re-afirmación)
ALTER TABLE IF EXISTS public.logs_auditoria ENABLE ROW LEVEL SECURITY;

DO $$ BEGIN RAISE NOTICE '✅ Sistema de seguridad RLS actualizado y reforzado.'; END $$;
