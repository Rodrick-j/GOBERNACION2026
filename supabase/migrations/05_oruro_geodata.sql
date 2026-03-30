-- ============================================================
-- GOBERNACION 2026 — DATOS GEOGRÁFICOS COMPLETOS DE ORURO
-- Provincias, Municipios y Circunscripciones (C-29 a C-32)
-- ============================================================

-- ============================================================
-- TABLA: CIRCUNSCRIPCIONES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.circunscripciones (
    id          SERIAL PRIMARY KEY,
    codigo      TEXT NOT NULL UNIQUE,  -- 'C-29', 'C-30', etc.
    nombre      TEXT NOT NULL,
    tipo        TEXT NOT NULL DEFAULT 'uninominal',
    descripcion TEXT,
    departamento_id INT REFERENCES public.departamentos(id)
);

ALTER TABLE public.circunscripciones ENABLE ROW LEVEL SECURITY;
CREATE POLICY "auth_read_circunscripciones" ON public.circunscripciones
    FOR SELECT USING (auth.role() = 'authenticated');

-- ============================================================
-- TABLA: RELACIÓN MUNICIPIO <-> CIRCUNSCRIPCIÓN
-- ============================================================
CREATE TABLE IF NOT EXISTS public.municipio_circunscripcion (
    municipio_id         INT NOT NULL REFERENCES public.municipios(id) ON DELETE CASCADE,
    circunscripcion_id   INT NOT NULL REFERENCES public.circunscripciones(id) ON DELETE CASCADE,
    es_parcial           BOOLEAN DEFAULT FALSE,  -- TRUE si el municipio se divide (ej: Oruro capital entre C-29 y C-30)
    zona_descripcion     TEXT,                   -- ej: 'Zona Sur y Este', 'Zona Norte y Centro'
    PRIMARY KEY (municipio_id, circunscripcion_id)
);

ALTER TABLE public.municipio_circunscripcion ENABLE ROW LEVEL SECURITY;
CREATE POLICY "auth_read_muni_circ" ON public.municipio_circunscripcion
    FOR SELECT USING (auth.role() = 'authenticated');

-- ============================================================
-- INSERTAR CIRCUNSCRIPCIONES DE ORURO
-- ============================================================
INSERT INTO public.circunscripciones (codigo, nombre, tipo, descripcion, departamento_id)
SELECT c.codigo, c.nombre, 'uninominal', c.descripcion, d.id
FROM public.departamentos d,
(VALUES
  ('C-29', 'Circunscripción 29', 'Zona Sur y Este del municipio de Oruro capital. Área netamente urbana.'),
  ('C-30', 'Circunscripción 30', 'Zona Norte y Centro del municipio de Oruro capital. Área netamente urbana.'),
  ('C-31', 'Circunscripción 31', 'Municipios rurales de Cercado (Caracollo, El Choro, Soracachi) y provincias: Tomás Barrón, Sajama, Atahuallpa (Sabaya), Litoral, Puerto de Mejillones, Nor Carangas, San Pedro de Totora, Saucari.'),
  ('C-32', 'Circunscripción 32', 'Provincias: Pantaleón Dalence, Poopó, Abaroa, Sebastián Pagador, Ladislao Cabrera, Carangas, Sur Carangas.')
) AS c(codigo, nombre, descripcion)
WHERE d.codigo = 'ORU'
ON CONFLICT (codigo) DO NOTHING;

-- ============================================================
-- INSERTAR PROVINCIAS COMPLETAS DE ORURO
-- (Reemplaza los datos previos con la lista oficial completa)
-- ============================================================
WITH dpto AS (SELECT id FROM public.departamentos WHERE codigo = 'ORU')
INSERT INTO public.provincias (nombre, codigo, departamento_id)
SELECT p.nombre, p.codigo, dpto.id FROM dpto,
(VALUES
  ('Cercado',               'ORU-CER'),
  ('Abaroa',                'ORU-ABA'),
  ('Carangas',              'ORU-CAR'),
  ('Sajama',                'ORU-SAJ'),
  ('Litoral',               'ORU-LIT'),
  ('Poopó',                 'ORU-POO'),
  ('Pantaleón Dalence',     'ORU-DAL'),
  ('Ladislao Cabrera',      'ORU-CAB'),
  ('Atahuallpa',            'ORU-ATA'),
  ('Saucari',               'ORU-SAU'),
  ('Tomas Barrón',          'ORU-BAR'),
  ('Sur Carangas',          'ORU-SCA'),
  ('San Pedro de Totora',   'ORU-TOT'),
  ('Sebastián Pagador',     'ORU-PAG'),
  ('Puerto de Mejillones',  'ORU-MEJ'),
  ('Nor Carangas',          'ORU-NCA')
) AS p(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- ============================================================
-- INSERTAR MUNICIPIOS POR PROVINCIA
-- ============================================================

-- CERCADO
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-CER')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Oruro',       'MUN-ORU-001'),
  ('Caracollo',   'MUN-ORU-002'),
  ('El Choro',    'MUN-ORU-003'),
  ('Soracachi',   'MUN-ORU-004')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- ABAROA
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-ABA')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Challapata',  'MUN-ORU-005'),
  ('Quillacas',   'MUN-ORU-006')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- CARANGAS
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-CAR')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Corque',      'MUN-ORU-007'),
  ('Choquecota',  'MUN-ORU-008')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- SAJAMA
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-SAJ')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Curahuara de Carangas', 'MUN-ORU-009'),
  ('Turco',                 'MUN-ORU-010')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- LITORAL
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-LIT')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Huachacalla',              'MUN-ORU-011'),
  ('Escara',                   'MUN-ORU-012'),
  ('Cruz de Machacamarca',     'MUN-ORU-013'),
  ('Yunguyo del Litoral',      'MUN-ORU-014'),
  ('Esmeralda',                'MUN-ORU-015')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- POOPÓ
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-POO')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Poopó',       'MUN-ORU-016'),
  ('Pazña',       'MUN-ORU-017'),
  ('Antequera',   'MUN-ORU-018')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- PANTALEÓN DALENCE
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-DAL')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Huanuni',       'MUN-ORU-019'),
  ('Machacamarca',  'MUN-ORU-020')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- LADISLAO CABRERA
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-CAB')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Salinas de Garci Mendoza', 'MUN-ORU-021'),
  ('Pampa Aullagas',           'MUN-ORU-022')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- ATAHUALLPA (SABAYA)
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-ATA')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Sabaya',   'MUN-ORU-023'),
  ('Coipasa',  'MUN-ORU-024'),
  ('Chipaya',  'MUN-ORU-025')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- SAUCARI
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-SAU')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Toledo', 'MUN-ORU-026')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- TOMAS BARRÓN
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-BAR')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Eucaliptus', 'MUN-ORU-027')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- SUR CARANGAS
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-SCA')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Santiago de Andamarca', 'MUN-ORU-028'),
  ('Belén de Andamarca',    'MUN-ORU-029')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- SAN PEDRO DE TOTORA
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-TOT')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('San Pedro de Totora', 'MUN-ORU-030')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- SEBASTIÁN PAGADOR
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-PAG')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Santiago de Huari', 'MUN-ORU-031')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- PUERTO DE MEJILLONES
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-MEJ')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('La Rivera',   'MUN-ORU-032'),
  ('Todos Santos','MUN-ORU-033'),
  ('Carangas',    'MUN-ORU-034')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- NOR CARANGAS
WITH prov AS (SELECT id FROM public.provincias WHERE codigo = 'ORU-NCA')
INSERT INTO public.municipios (nombre, codigo, provincia_id)
SELECT m.nombre, m.codigo, prov.id FROM prov,
(VALUES
  ('Huayllamarca', 'MUN-ORU-035')
) AS m(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- ============================================================
-- ASIGNAR MUNICIPIOS A CIRCUNSCRIPCIONES
-- ============================================================

-- C-29: Oruro capital (zona Sur y Este) — municipio parcial
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial, zona_descripcion)
SELECT m.id, c.id, TRUE, 'Zona Sur y Este'
FROM public.municipios m, public.circunscripciones c
WHERE m.codigo = 'MUN-ORU-001' AND c.codigo = 'C-29'
ON CONFLICT DO NOTHING;

-- C-30: Oruro capital (zona Norte y Centro) — municipio parcial
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial, zona_descripcion)
SELECT m.id, c.id, TRUE, 'Zona Norte y Centro'
FROM public.municipios m, public.circunscripciones c
WHERE m.codigo = 'MUN-ORU-001' AND c.codigo = 'C-30'
ON CONFLICT DO NOTHING;

-- C-31: Municipios rurales de Cercado + provincias norte/occidente
-- Cercado rural: Caracollo, El Choro, Soracachi
-- Tomas Barrón: Eucaliptus
-- Sajama: Curahuara de Carangas, Turco
-- Atahuallpa (Sabaya): Sabaya, Coipasa, Chipaya
-- Litoral: Huachacalla, Escara, Cruz de Machacamarca, Yunguyo del Litoral, Esmeralda
-- Puerto de Mejillones: La Rivera, Todos Santos, Carangas
-- Nor Carangas: Huayllamarca
-- San Pedro de Totora: San Pedro de Totora
-- Saucari: Toledo
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial)
SELECT m.id, c.id, FALSE
FROM public.municipios m, public.circunscripciones c
WHERE c.codigo = 'C-31'
AND m.codigo IN (
  'MUN-ORU-002', -- Caracollo
  'MUN-ORU-003', -- El Choro
  'MUN-ORU-004', -- Soracachi
  'MUN-ORU-009', -- Curahuara de Carangas
  'MUN-ORU-010', -- Turco
  'MUN-ORU-011', -- Huachacalla
  'MUN-ORU-012', -- Escara
  'MUN-ORU-013', -- Cruz de Machacamarca
  'MUN-ORU-014', -- Yunguyo del Litoral
  'MUN-ORU-015', -- Esmeralda
  'MUN-ORU-023', -- Sabaya
  'MUN-ORU-024', -- Coipasa
  'MUN-ORU-025', -- Chipaya
  'MUN-ORU-026', -- Toledo (Saucari)
  'MUN-ORU-027', -- Eucaliptus (Tomas Barrón)
  'MUN-ORU-030', -- San Pedro de Totora
  'MUN-ORU-032', -- La Rivera
  'MUN-ORU-033', -- Todos Santos
  'MUN-ORU-034', -- Carangas (Mejillones)
  'MUN-ORU-035'  -- Huayllamarca (Nor Carangas)
)
ON CONFLICT DO NOTHING;

-- C-32: Provincias sur y centro
-- Pantaleón Dalence: Huanuni, Machacamarca
-- Poopó: Poopó, Pazña, Antequera
-- Abaroa: Challapata, Quillacas
-- Sebastián Pagador: Santiago de Huari
-- Ladislao Cabrera: Salinas de Garci Mendoza, Pampa Aullagas
-- Carangas: Corque, Choquecota
-- Sur Carangas: Santiago de Andamarca, Belén de Andamarca
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial)
SELECT m.id, c.id, FALSE
FROM public.municipios m, public.circunscripciones c
WHERE c.codigo = 'C-32'
AND m.codigo IN (
  'MUN-ORU-005', -- Challapata (Abaroa)
  'MUN-ORU-006', -- Quillacas (Abaroa)
  'MUN-ORU-007', -- Corque (Carangas)
  'MUN-ORU-008', -- Choquecota (Carangas)
  'MUN-ORU-016', -- Poopó
  'MUN-ORU-017', -- Pazña
  'MUN-ORU-018', -- Antequera
  'MUN-ORU-019', -- Huanuni (Pantaleón Dalence)
  'MUN-ORU-020', -- Machacamarca (Pantaleón Dalence)
  'MUN-ORU-021', -- Salinas de Garci Mendoza (Ladislao Cabrera)
  'MUN-ORU-022', -- Pampa Aullagas (Ladislao Cabrera)
  'MUN-ORU-028', -- Santiago de Andamarca (Sur Carangas)
  'MUN-ORU-029', -- Belén de Andamarca (Sur Carangas)
  'MUN-ORU-031'  -- Santiago de Huari (Sebastián Pagador)
)
ON CONFLICT DO NOTHING;

-- ============================================================
-- VISTA: MUNICIPIOS CON SU CIRCUNSCRIPCIÓN (para el admin panel)
-- ============================================================
CREATE OR REPLACE VIEW public.municipios_con_circunscripcion AS
SELECT
    m.id AS municipio_id,
    m.nombre AS municipio,
    m.codigo AS municipio_codigo,
    p.nombre AS provincia,
    p.codigo AS provincia_codigo,
    c.codigo AS circunscripcion,
    c.nombre AS circunscripcion_nombre,
    mc.es_parcial,
    mc.zona_descripcion
FROM public.municipios m
JOIN public.provincias p ON p.id = m.provincia_id
LEFT JOIN public.municipio_circunscripcion mc ON mc.municipio_id = m.id
LEFT JOIN public.circunscripciones c ON c.id = mc.circunscripcion_id
ORDER BY c.codigo, p.nombre, m.nombre;

-- ============================================================
-- VISTA ACTUALIZADA: RESUMEN POR CIRCUNSCRIPCIÓN
-- Para el dashboard de conteo real
-- ============================================================
CREATE OR REPLACE VIEW public.resumen_por_circunscripcion AS
SELECT
    c.codigo AS circunscripcion,
    c.nombre AS circunscripcion_nombre,
    COUNT(DISTINCT ms.id) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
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
FROM public.circunscripciones c
LEFT JOIN public.municipio_circunscripcion mc ON mc.circunscripcion_id = c.id
LEFT JOIN public.municipios mu ON mu.id = mc.municipio_id
LEFT JOIN public.zonas z ON z.municipio_id = mu.id
LEFT JOIN public.recintos r ON r.zona_id = z.id
LEFT JOIN public.mesas ms ON ms.recinto_id = r.id
LEFT JOIN public.resultados_mesa rm ON rm.mesa_id = ms.id
GROUP BY c.id, c.codigo, c.nombre
ORDER BY c.codigo;

-- ============================================================
-- VERIFICACIÓN — Contar registros insertados
-- ============================================================
DO $$
DECLARE
    n_prov INT;
    n_muni INT;
    n_circ INT;
    n_rel  INT;
BEGIN
    SELECT COUNT(*) INTO n_prov FROM public.provincias WHERE codigo LIKE 'ORU-%';
    SELECT COUNT(*) INTO n_muni FROM public.municipios WHERE codigo LIKE 'MUN-ORU-%';
    SELECT COUNT(*) INTO n_circ FROM public.circunscripciones WHERE codigo LIKE 'C-%';
    SELECT COUNT(*) INTO n_rel  FROM public.municipio_circunscripcion;
    RAISE NOTICE '✅ Provincias: % | Municipios: % | Circunscripciones: % | Relaciones: %',
        n_prov, n_muni, n_circ, n_rel;
END $$;
