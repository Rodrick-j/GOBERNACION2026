-- ============================================================
-- GOBERNACION 2026 — OPTIMIZACION DE RENDIMIENTO
-- Índices para agilizar consultas territoriales y estadísticas
-- ============================================================

-- 1. Índices en MILITANTES para filtros rápidos por Recinto y Mesa
-- Esto acelera drásticamente la 'Pestaña de Filtros' y los 'KPIS' del Dashboard
CREATE INDEX IF NOT EXISTS idx_militantes_recinto      ON public.militantes(recinto_id);
CREATE INDEX IF NOT EXISTS idx_militantes_mesa         ON public.militantes(mesa_id);

-- 2. Índice en RESULTADOS_MESA para acelerar la relación con mesas
-- Vital para las vistas de Resumen Regional
CREATE INDEX IF NOT EXISTS idx_resultados_mesa_id      ON public.resultados_mesa(mesa_id);

-- 3. Índice compuesto para consultas por Elección (Escalabilidad)
CREATE INDEX IF NOT EXISTS idx_resultados_eleccion_mesa ON public.resultados_mesa(eleccion_id, mesa_id);

-- 4. Optimización de Auditoría para no degradar el Insert de Resultados
-- Buscaremos por tabla en orden cronológico descendente en la tabla unificada
CREATE INDEX IF NOT EXISTS idx_auditoria_tabla_fecha   ON public.logs_auditoria(tabla, created_at DESC);

-- 5. ANALYZE para actualizar las estadísticas de consulta del planificador
ANALYZE public.militantes;
ANALYZE public.resultados_mesa;
ANALYZE public.recintos;
