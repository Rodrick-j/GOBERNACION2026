-- ============================================================
-- GOBERNACION 2026 — ESTADOS DE RESULTADOS
-- Añadiendo 'completado' a los estados permitidos
-- ============================================================

-- 1. Eliminar la restricción antigua
ALTER TABLE public.resultados_mesa 
DROP CONSTRAINT IF EXISTS resultados_mesa_estado_check;

-- 2. Añadir la nueva restricción con 'completado' incluido
ALTER TABLE public.resultados_mesa 
ADD CONSTRAINT resultados_mesa_estado_check 
CHECK (estado IN ('pendiente', 'cargado', 'completado', 'verificado', 'observado'));

-- Comentario para el log de Supabase
COMMENT ON CONSTRAINT resultados_mesa_estado_check ON public.resultados_mesa 
IS 'Permite los estados: pendiente, cargado, completado (con foto), verificado y observado';
