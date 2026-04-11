-- ============================================================
-- GOBERNACION 2026 — LIMPIEZA Y CORRECCIÓN DE UNICIDAD
-- Solo afecta a la tabla 'resultados_mesa' para permitir votación
-- ============================================================

-- 1. LIMPIEZA DE DUPLICADOS
-- Buscamos registros repetidos para una misma mesa y dejamos solo el más reciente.
DELETE FROM public.resultados_mesa
WHERE id IN (
    SELECT id
    FROM (
        SELECT id,
               ROW_NUMBER() OVER (
                   PARTITION BY eleccion_id, mesa_id 
                   ORDER BY updated_at DESC, created_at DESC
               ) as row_num
        FROM public.resultados_mesa
    ) t
    WHERE t.row_num > 1
);

-- 2. ASEGURAR RESTRICCIÓN COMPUESTA (eleccion_id, mesa_id)
-- Esto es lo que espera el código de la aplicación.
DO $$ 
BEGIN
    -- Intentamos crear la restricción si no existe
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint 
        WHERE conname = 'resultados_mesa_eleccion_id_mesa_id_key'
    ) THEN
        ALTER TABLE public.resultados_mesa 
        ADD CONSTRAINT resultados_mesa_eleccion_id_mesa_id_key UNIQUE (eleccion_id, mesa_id);
    END IF;
END $$;

-- 3. ASEGURAR ÍNDICE ÚNICO EN mesa_id
-- Facilita que PostgreSQL encuentre un índice válido para el onConflict.
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_indexes 
        WHERE tablename = 'resultados_mesa' AND indexname = 'idx_resultados_mesa_unique'
    ) THEN
        CREATE UNIQUE INDEX idx_resultados_mesa_unique ON public.resultados_mesa(mesa_id);
    END IF;
END $$;

DO $$ BEGIN RAISE NOTICE '✅ Limpieza completada y restricciones activadas en resultados_mesa.'; END $$;
