-- ============================================================
-- VISTA: RESUMEN POR RECINTO (para el Mapa en Vivo)
-- ============================================================

CREATE OR REPLACE VIEW public.resumen_por_recinto AS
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

-- Políticas de lectura para la vista
ALTER VIEW public.resumen_por_recinto SET (security_invoker = on);
