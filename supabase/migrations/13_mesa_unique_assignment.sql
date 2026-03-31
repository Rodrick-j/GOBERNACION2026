-- ============================================================
-- GOBERNACION 2026 — RESTRICCIÓN DE MESA ÚNICA
-- Evita asignar múltiples titulares/suplentes a la misma mesa
-- ============================================================

-- 1. Agregar columna de rol electoral (Titular/Suplente)
ALTER TABLE public.militantes 
ADD COLUMN IF NOT EXISTS rol_electoral TEXT DEFAULT 'titular' 
CHECK (rol_electoral IN ('titular', 'suplente'));

-- 2. Limpieza de datos previos (Opcional)
-- Si hay mesas con múltiples personas, esta restricción fallará al crearse.
-- Por ahora, la crearemos solo para registros futuros si hay conflicto, 
-- pero lo ideal es que sea estricta.

-- 3. Crear la restricción de unicidad
-- Esto garantiza que por cada mesa_id, solo pueda existir un 'titular' y un 'suplente'.
-- Excluimos los casos donde mesa_id es NULL.
CREATE UNIQUE INDEX IF NOT EXISTS idx_unico_delegado_por_mesa 
ON public.militantes (mesa_id, rol_electoral) 
WHERE mesa_id IS NOT NULL;

COMMENT ON COLUMN public.militantes.rol_electoral IS 'Rol del militante en la mesa electoral (titular o suplente).';
