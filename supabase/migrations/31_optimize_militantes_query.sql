-- ============================================================
-- 31: OPTIMIZACIÓN DE RENDIMIENTO (VISTAS + TRIGRAMAS)
-- Acelera la búsqueda de militantes y simplifica el frontend
-- ============================================================

-- 1. Habilitar extensión para búsqueda difusa (fuzzy search)
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- 2. Índices Trigram (GIN) para búsquedas con ILIKE %termino%
-- Esto hace que buscar "Margot" sea instantáneo aunque haya 100k registros.
CREATE INDEX IF NOT EXISTS idx_militantes_trgm_nombre ON public.militantes USING gin (nombre gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_militantes_trgm_paterno ON public.militantes USING gin (apellido_paterno gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_militantes_trgm_ci ON public.militantes USING gin (ci gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_militantes_trgm_carnet ON public.militantes USING gin (numero_carnet gin_trgm_ops);

-- 3. Índice B-Tree para ordenamiento predeterminado (Cronológico)
CREATE INDEX IF NOT EXISTS idx_militantes_created_at ON public.militantes(created_at DESC);

-- 4. VISTA DETALLADA FLAT (Aplanada)
-- Evita que el frontend tenga que hacer 5 JOINs manuales cada vez.
CREATE OR REPLACE VIEW public.v_militantes_detallados AS
SELECT 
    m.*,
    r.nombre AS recinto_nombre,
    r.distrito AS recinto_distrito,
    z.nombre AS zona_nombre,
    mu.nombre AS municipio_nombre,
    p.nombre AS provincia_nombre,
    ms.numero AS mesa_numero,
    -- Concatenación para búsqueda global fácil
    (m.nombre || ' ' || m.apellido_paterno || ' ' || COALESCE(m.apellido_materno, '')) AS nombre_completo
FROM public.militantes m
LEFT JOIN public.recintos r ON r.id = m.recinto_id
LEFT JOIN public.zonas z ON z.id = r.zona_id
LEFT JOIN public.municipios mu ON mu.id = z.municipio_id
LEFT JOIN public.provincias p ON p.id = mu.provincia_id
LEFT JOIN public.mesas ms ON ms.id = m.mesa_id;

-- 5. Permisos para la vista
GRANT SELECT ON public.v_militantes_detallados TO authenticated;
GRANT SELECT ON public.v_militantes_detallados TO anon;
GRANT SELECT ON public.v_militantes_detallados TO service_role;

DO $$ BEGIN RAISE NOTICE '✅ Optimización de búsqueda y vista detallada completada.'; END $$;
