-- ============================================================
-- GOBERNACION 2026 — PAPELETAS NO UTILIZADAS
-- Añadiendo campo de control de material electoral
-- ============================================================

-- 1. Añadir columna a la tabla de resultados
ALTER TABLE public.resultados_mesa 
ADD COLUMN IF NOT EXISTS papeletas_no_utilizadas INT NOT NULL DEFAULT 0;

-- 2. Actualizar VISTA RESUMEN POR MUNICIPIO
DROP VIEW IF EXISTS public.resumen_por_municipio CASCADE;
CREATE VIEW public.resumen_por_municipio AS
SELECT
    m.id AS municipio_id,
    m.nombre AS municipio,
    p.nombre AS provincia,
    COUNT(DISTINCT ms.id) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COUNT(DISTINCT ms.id) - COUNT(DISTINCT rm.mesa_id) AS mesas_pendientes,
    COALESCE(SUM(rm.votos_jachajakisa), 0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria), 0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos), 0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos), 0) AS total_nulos,
    COALESCE(SUM(rm.papeletas_no_utilizadas), 0) AS total_no_utilizadas, -- NUEVO CAMPO
    COALESCE(SUM(rm.total_votos), 0) AS total_votos,
    CASE
        WHEN COALESCE(SUM(rm.total_votos), 0) = 0 THEN 0
        ELSE ROUND((SUM(rm.votos_jachajakisa)::DECIMAL / NULLIF(SUM(rm.votos_jachajakisa + rm.votos_patria), 0)) * 100, 2)
    END AS pct_jachajakisa,
    CASE
        WHEN COALESCE(SUM(rm.total_votos), 0) = 0 THEN 0
        ELSE ROUND((SUM(rm.votos_patria)::DECIMAL / NULLIF(SUM(rm.votos_jachajakisa + rm.votos_patria), 0)) * 100, 2)
    END AS pct_patria
FROM public.municipios m
LEFT JOIN public.provincias p ON p.id = m.provincia_id
LEFT JOIN public.zonas z ON z.municipio_id = m.id
LEFT JOIN public.recintos r ON r.zona_id = z.id
LEFT JOIN public.mesas ms ON ms.recinto_id = r.id
LEFT JOIN public.resultados_mesa rm ON rm.mesa_id = ms.id
GROUP BY m.id, m.nombre, p.nombre;

-- 3. Actualizar VISTA RESUMEN GLOBAL
DROP VIEW IF EXISTS public.resumen_global CASCADE;
CREATE VIEW public.resumen_global AS
SELECT
    (SELECT COUNT(*) FROM public.mesas WHERE activa = TRUE) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COALESCE(SUM(rm.votos_jachajakisa), 0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria), 0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos), 0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos), 0) AS total_nulos,
    COALESCE(SUM(rm.papeletas_no_utilizadas), 0) AS total_no_utilizadas, -- NUEVO CAMPO
    COALESCE(SUM(rm.total_votos), 0) AS total_votos,
    CASE
        WHEN COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria), 0) = 0 THEN 0
        ELSE ROUND((SUM(rm.votos_jachajakisa)::DECIMAL / SUM(rm.votos_jachajakisa + rm.votos_patria)) * 100, 2)
    END AS pct_jachajakisa,
    CASE
        WHEN COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria), 0) = 0 THEN 0
        ELSE ROUND((SUM(rm.votos_patria)::DECIMAL / SUM(rm.votos_jachajakisa + rm.votos_patria)) * 100, 2)
    END AS pct_patria
FROM public.resultados_mesa rm
WHERE rm.estado != 'observado';

-- 4. Actualizar VISTA RESUMEN POR RECINTO (para el Mapa)
DROP VIEW IF EXISTS public.resumen_por_recinto CASCADE;
CREATE VIEW public.resumen_por_recinto AS
SELECT
    r.id AS recinto_id,
    r.nombre AS recinto,
    r.lat,
    r.lon,
    m.nombre AS municipio,
    p.nombre AS provincia,
    COUNT(DISTINCT ms.id) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COALESCE(SUM(rm.votos_jachajakisa), 0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria), 0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos), 0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos), 0) AS total_nulos,
    COALESCE(SUM(rm.papeletas_no_utilizadas), 0) AS total_no_utilizadas, -- NUEVO CAMPO
    COALESCE(SUM(rm.total_votos), 0) AS total_votos,
    CASE
        WHEN COALESCE(SUM(rm.votos_jachajakisa), 0) > COALESCE(SUM(rm.votos_patria), 0) THEN 'JACHAJAKISA'
        WHEN COALESCE(SUM(rm.votos_patria), 0) > COALESCE(SUM(rm.votos_jachajakisa), 0) THEN 'PATRIA-ORURO'
        WHEN COALESCE(SUM(rm.total_votos), 0) > 0 THEN 'EMPATE'
        ELSE 'SIN DATOS'
    END AS tendencia
FROM public.recintos r
JOIN public.zonas z ON z.id = r.zona_id
JOIN public.municipios m ON m.id = z.municipio_id
JOIN public.provincias p ON p.id = m.provincia_id
LEFT JOIN public.mesas ms ON ms.recinto_id = r.id
LEFT JOIN public.resultados_mesa rm ON rm.mesa_id = ms.id
GROUP BY r.id, r.nombre, r.lat, r.lon, m.nombre, p.nombre;
