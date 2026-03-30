-- ============================================================
-- LIMPIEZA Y UNIFICACIÓN DE GEODATA ORURO
-- ============================================================

-- 1. Eliminar duplicados o provincias mal nombradas
DELETE FROM public.provincias 
WHERE codigo NOT IN (
  'ORU-CER', 'ORU-ABA', 'ORU-CAR', 'ORU-SAJ', 'ORU-LIT', 'ORU-POO', 
  'ORU-DAL', 'ORU-CAB', 'ORU-ATA', 'ORU-SAU', 'ORU-BAR', 'ORU-SCA', 
  'ORU-TOT', 'ORU-PAG', 'ORU-MEJ', 'ORU-NCA'
);

-- Asegurar nombres oficiales
UPDATE public.provincias SET nombre = 'Abaroa' WHERE codigo = 'ORU-ABA';
UPDATE public.provincias SET nombre = 'Carangas' WHERE codigo = 'ORU-CAR';
UPDATE public.provincias SET nombre = 'Sur Carangas' WHERE codigo = 'ORU-SCA';
UPDATE public.provincias SET nombre = 'Tomas Barrón' WHERE codigo = 'ORU-BAR';

-- 2. Asegurar que municipios apunten a las provincias correctas (códigos ORU-XXX)
-- Challapata y Quillacas -> Abaroa (ABA)
UPDATE public.municipios SET provincia_id = (SELECT id FROM public.provincias WHERE codigo = 'ORU-ABA')
WHERE codigo IN ('MUN-ORU-005', 'MUN-ORU-006');

-- 3. Crear ZONAS Y MESAS para que aparezcan en el dashboard (por lo menos 1 de prueba si no hay)
INSERT INTO public.zonas (nombre, municipio_id)
SELECT 'Zona Central', id FROM public.municipios m
WHERE NOT EXISTS (SELECT 1 FROM public.zonas z WHERE z.municipio_id = m.id);

INSERT INTO public.recintos (nombre, direccion, zona_id)
SELECT 'Recinto Municipal', 'Plaza Principal', id FROM public.zonas z
WHERE NOT EXISTS (SELECT 1 FROM public.recintos r WHERE r.zona_id = z.id);

INSERT INTO public.mesas (numero, recinto_id, total_habilitados)
SELECT '1', id, 250 FROM public.recintos r
WHERE NOT EXISTS (SELECT 1 FROM public.mesas m WHERE m.recinto_id = r.id);

-- 4. Re-crear la vista de resumen por municipio por si acaso
CREATE OR REPLACE VIEW public.resumen_por_municipio AS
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
    COALESCE(SUM(rm.total_votos), 0) AS total_votos,
    CASE
        WHEN COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria), 0) = 0 THEN 0
        ELSE ROUND((SUM(rm.votos_jachajakisa)::DECIMAL / NULLIF(SUM(rm.votos_jachajakisa + rm.votos_patria), 0)) * 100, 2)
    END AS pct_jachajakisa,
    CASE
        WHEN COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria), 0) = 0 THEN 0
        ELSE ROUND((SUM(rm.votos_patria)::DECIMAL / NULLIF(SUM(rm.votos_jachajakisa + rm.votos_patria), 0)) * 100, 2)
    END AS pct_patria
FROM public.municipios m
JOIN public.provincias p ON p.id = m.provincia_id
LEFT JOIN public.zonas z ON z.municipio_id = m.id
LEFT JOIN public.recintos r ON r.zona_id = z.id
LEFT JOIN public.mesas ms ON ms.recinto_id = r.id
LEFT JOIN public.resultados_mesa rm ON rm.mesa_id = ms.id
GROUP BY m.id, m.nombre, p.nombre;
