-- ╔══════════════════════════════════════════════════════════════╗
-- ║   GOBERNACION 2026 — MIGRACIÓN COMPLETA ÚNICA               ║
-- ║   JACHAJAKISA vs PATRIA-ORURO — Oruro, Bolivia              ║
-- ║   Ejecutar TODO este archivo de una sola vez                 ║
-- ╚══════════════════════════════════════════════════════════════╝

-- ============================================================
-- PASO 1: EXTENSIONES
-- ============================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- PASO 2: ROLES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.roles (
    id          SERIAL PRIMARY KEY,
    nombre      TEXT NOT NULL UNIQUE,
    descripcion TEXT,
    nivel       INT NOT NULL DEFAULT 0
);

INSERT INTO public.roles (nombre, descripcion, nivel) VALUES
  ('superadmin',       'Acceso total al sistema',              100),
  ('coordinador_dpto', 'Coordinador a nivel de departamento',   80),
  ('coordinador_muni', 'Coordinador a nivel de municipio',      60),
  ('capturista',       'Solo puede registrar y cargar datos',   40),
  ('auditor',          'Lectura total, sin escritura',          50),
  ('militante',        'Solo puede ver su propio perfil',       10)
ON CONFLICT (nombre) DO NOTHING;

-- ============================================================
-- PASO 3: JERARQUÍA TERRITORIAL
-- ============================================================
CREATE TABLE IF NOT EXISTS public.departamentos (
    id     SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL UNIQUE,
    codigo TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS public.provincias (
    id              SERIAL PRIMARY KEY,
    nombre          TEXT NOT NULL,
    codigo          TEXT NOT NULL UNIQUE,
    departamento_id INT NOT NULL REFERENCES public.departamentos(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS public.municipios (
    id           SERIAL PRIMARY KEY,
    nombre       TEXT NOT NULL,
    codigo       TEXT NOT NULL UNIQUE,
    provincia_id INT NOT NULL REFERENCES public.provincias(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS public.zonas (
    id           SERIAL PRIMARY KEY,
    nombre       TEXT NOT NULL,
    municipio_id INT NOT NULL REFERENCES public.municipios(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS public.recintos (
    id              SERIAL PRIMARY KEY,
    nombre          TEXT NOT NULL,
    direccion       TEXT,
    zona_id         INT NOT NULL REFERENCES public.zonas(id) ON DELETE CASCADE,
    lat             DECIMAL(10,8),
    lon             DECIMAL(11,8),
    distrito        TEXT,
    circunscripcion TEXT
);

CREATE TABLE IF NOT EXISTS public.mesas (
    id                SERIAL PRIMARY KEY,
    numero            TEXT NOT NULL,
    recinto_id        INT NOT NULL REFERENCES public.recintos(id) ON DELETE CASCADE,
    total_habilitados INT DEFAULT 0,
    activa            BOOLEAN DEFAULT TRUE,
    UNIQUE(numero, recinto_id)
);

-- ============================================================
-- PASO 4: CIRCUNSCRIPCIONES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.circunscripciones (
    id              SERIAL PRIMARY KEY,
    codigo          TEXT NOT NULL UNIQUE,
    nombre          TEXT NOT NULL,
    tipo            TEXT NOT NULL DEFAULT 'uninominal',
    descripcion     TEXT,
    departamento_id INT REFERENCES public.departamentos(id)
);

CREATE TABLE IF NOT EXISTS public.municipio_circunscripcion (
    municipio_id        INT NOT NULL REFERENCES public.municipios(id) ON DELETE CASCADE,
    circunscripcion_id  INT NOT NULL REFERENCES public.circunscripciones(id) ON DELETE CASCADE,
    es_parcial          BOOLEAN DEFAULT FALSE,
    zona_descripcion    TEXT,
    PRIMARY KEY (municipio_id, circunscripcion_id)
);

-- ============================================================
-- PASO 5: USUARIOS
-- ============================================================
CREATE TABLE IF NOT EXISTS public.usuarios (
    id           UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    nombre       TEXT NOT NULL,
    apellido     TEXT NOT NULL,
    ci           TEXT UNIQUE,
    telefono     TEXT,
    email        TEXT,
    rol_id       INT NOT NULL REFERENCES public.roles(id),
    municipio_id INT REFERENCES public.municipios(id),
    activo       BOOLEAN DEFAULT TRUE,
    created_at   TIMESTAMPTZ DEFAULT NOW(),
    updated_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- PASO 6: MILITANTES
-- ============================================================
DO $$ BEGIN
    CREATE TYPE public.estado_militante AS ENUM ('activo', 'inactivo', 'suspendido', 'candidato');
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

CREATE TABLE IF NOT EXISTS public.militantes (
    id               UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre           TEXT NOT NULL,
    apellido_paterno TEXT NOT NULL,
    apellido_materno TEXT,
    ci               TEXT NOT NULL UNIQUE,
    fecha_nacimiento DATE,
    genero           TEXT CHECK (genero IN ('M','F','O')),
    telefono         TEXT,
    email            TEXT,
    direccion        TEXT,
    municipio_id     INT REFERENCES public.municipios(id),
    zona_id          INT REFERENCES public.zonas(id),
    recinto_id       INT REFERENCES public.recintos(id),
    mesa_id          INT REFERENCES public.mesas(id),
    numero_carnet    TEXT UNIQUE,
    fecha_afiliacion DATE DEFAULT CURRENT_DATE,
    cargo_interno    TEXT,
    estado           public.estado_militante DEFAULT 'activo',
    foto_url         TEXT,
    ci_url           TEXT,
    registrado_por   UUID REFERENCES public.usuarios(id),
    created_at       TIMESTAMPTZ DEFAULT NOW(),
    updated_at       TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.actividad_militante (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    militante_id  UUID NOT NULL REFERENCES public.militantes(id) ON DELETE CASCADE,
    tipo          TEXT NOT NULL,
    descripcion   TEXT,
    fecha         TIMESTAMPTZ DEFAULT NOW(),
    registrado_por UUID REFERENCES public.usuarios(id)
);

CREATE TABLE IF NOT EXISTS public.documentos (
    id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    militante_id UUID REFERENCES public.militantes(id) ON DELETE CASCADE,
    tipo         TEXT NOT NULL,
    nombre       TEXT NOT NULL,
    url          TEXT NOT NULL,
    bucket       TEXT NOT NULL DEFAULT 'gobernacion-docs',
    created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- PASO 7: CONTROL ELECTORAL
-- ============================================================
CREATE TABLE IF NOT EXISTS public.elecciones (
    id         SERIAL PRIMARY KEY,
    nombre     TEXT NOT NULL,
    fecha      DATE NOT NULL,
    tipo       TEXT NOT NULL,
    activa     BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.elecciones (nombre, fecha, tipo) VALUES
  ('Elecciones Subnacionales 2026', '2026-03-29', 'gobernacion')
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS public.resultados_mesa (
    id                 UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    eleccion_id        INT NOT NULL REFERENCES public.elecciones(id),
    mesa_id            INT NOT NULL REFERENCES public.mesas(id),
    votos_jachajakisa  INT NOT NULL DEFAULT 0 CHECK (votos_jachajakisa >= 0),
    votos_patria       INT NOT NULL DEFAULT 0 CHECK (votos_patria >= 0),
    votos_blancos      INT NOT NULL DEFAULT 0 CHECK (votos_blancos >= 0),
    votos_nulos        INT NOT NULL DEFAULT 0 CHECK (votos_nulos >= 0),
    total_votos        INT GENERATED ALWAYS AS (
        votos_jachajakisa + votos_patria + votos_blancos + votos_nulos
    ) STORED,
    acta_url           TEXT,
    estado             TEXT NOT NULL DEFAULT 'pendiente'
                       CHECK (estado IN ('pendiente','cargado','verificado','observado')),
    observacion        TEXT,
    cargado_por        UUID REFERENCES public.usuarios(id),
    verificado_por     UUID REFERENCES public.usuarios(id),
    created_at         TIMESTAMPTZ DEFAULT NOW(),
    updated_at         TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(eleccion_id, mesa_id)
);

CREATE TABLE IF NOT EXISTS public.auditoria_log (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tabla         TEXT NOT NULL,
    operacion     TEXT NOT NULL CHECK (operacion IN ('INSERT','UPDATE','DELETE')),
    registro_id   TEXT NOT NULL,
    datos_antes   JSONB,
    datos_despues JSONB,
    usuario_id    UUID,
    ip_address    TEXT,
    created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- PASO 8: FUNCIONES Y TRIGGERS
-- ============================================================
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at := NOW(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.generar_numero_carnet()
RETURNS TRIGGER AS $$
DECLARE anio TEXT; seq INT; BEGIN
    anio := TO_CHAR(NOW(), 'YYYY');
    SELECT COALESCE(MAX(CAST(SUBSTRING(numero_carnet FROM 10) AS INT)), 0) + 1
    INTO seq FROM public.militantes
    WHERE numero_carnet LIKE 'JACH-' || anio || '-%';
    NEW.numero_carnet := 'JACH-' || anio || '-' || LPAD(seq::TEXT, 6, '0');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.fn_audit_resultados()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public.auditoria_log(tabla, operacion, registro_id, datos_despues, usuario_id)
        VALUES('resultados_mesa','INSERT',NEW.id::TEXT,to_jsonb(NEW),NEW.cargado_por);
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO public.auditoria_log(tabla, operacion, registro_id, datos_antes, datos_despues, usuario_id)
        VALUES('resultados_mesa','UPDATE',NEW.id::TEXT,to_jsonb(OLD),to_jsonb(NEW),NEW.cargado_por);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION public.get_user_rol()
RETURNS TEXT AS $$
    SELECT r.nombre FROM public.usuarios u
    JOIN public.roles r ON r.id = u.rol_id
    WHERE u.id = auth.uid() LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER STABLE;

CREATE OR REPLACE FUNCTION public.get_user_municipio()
RETURNS INT AS $$
    SELECT municipio_id FROM public.usuarios WHERE id = auth.uid() LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER STABLE;

-- Triggers
DROP TRIGGER IF EXISTS trigger_generar_carnet       ON public.militantes;
DROP TRIGGER IF EXISTS trigger_militantes_updated_at ON public.militantes;
DROP TRIGGER IF EXISTS trigger_usuarios_updated_at   ON public.usuarios;
DROP TRIGGER IF EXISTS trigger_resultados_updated_at ON public.resultados_mesa;
DROP TRIGGER IF EXISTS trigger_audit_resultados      ON public.resultados_mesa;

CREATE TRIGGER trigger_generar_carnet
    BEFORE INSERT ON public.militantes FOR EACH ROW
    WHEN (NEW.numero_carnet IS NULL)
    EXECUTE FUNCTION public.generar_numero_carnet();

CREATE TRIGGER trigger_militantes_updated_at
    BEFORE UPDATE ON public.militantes FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trigger_usuarios_updated_at
    BEFORE UPDATE ON public.usuarios FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trigger_resultados_updated_at
    BEFORE UPDATE ON public.resultados_mesa FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trigger_audit_resultados
    AFTER INSERT OR UPDATE ON public.resultados_mesa FOR EACH ROW
    EXECUTE FUNCTION public.fn_audit_resultados();

-- ============================================================
-- PASO 9: ÍNDICES
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_provincias_dpto     ON public.provincias(departamento_id);
CREATE INDEX IF NOT EXISTS idx_municipios_prov     ON public.municipios(provincia_id);
CREATE INDEX IF NOT EXISTS idx_zonas_muni          ON public.zonas(municipio_id);
CREATE INDEX IF NOT EXISTS idx_recintos_zona       ON public.recintos(zona_id);
CREATE INDEX IF NOT EXISTS idx_mesas_recinto       ON public.mesas(recinto_id);
CREATE INDEX IF NOT EXISTS idx_usuarios_rol        ON public.usuarios(rol_id);
CREATE INDEX IF NOT EXISTS idx_usuarios_municipio  ON public.usuarios(municipio_id);
CREATE INDEX IF NOT EXISTS idx_militantes_ci       ON public.militantes(ci);
CREATE INDEX IF NOT EXISTS idx_militantes_municipio ON public.militantes(municipio_id);
CREATE INDEX IF NOT EXISTS idx_militantes_estado   ON public.militantes(estado);
CREATE INDEX IF NOT EXISTS idx_militantes_carnet   ON public.militantes(numero_carnet);
CREATE INDEX IF NOT EXISTS idx_militantes_nombre   ON public.militantes(apellido_paterno, nombre);
CREATE INDEX IF NOT EXISTS idx_resultados_mesa     ON public.resultados_mesa(mesa_id);
CREATE INDEX IF NOT EXISTS idx_resultados_eleccion ON public.resultados_mesa(eleccion_id);
CREATE INDEX IF NOT EXISTS idx_auditoria_tabla     ON public.auditoria_log(tabla, created_at DESC);

-- ============================================================
-- PASO 10: DATOS GEOGRÁFICOS — ORURO
-- ============================================================

-- Departamento
INSERT INTO public.departamentos (nombre, codigo) VALUES ('Oruro', 'ORU')
ON CONFLICT (codigo) DO NOTHING;

-- 16 Provincias oficiales
WITH dpto AS (SELECT id FROM public.departamentos WHERE codigo = 'ORU')
INSERT INTO public.provincias (nombre, codigo, departamento_id)
SELECT p.nombre, p.codigo, dpto.id FROM dpto,
(VALUES
  ('Cercado',              'ORU-CER'),
  ('Abaroa',               'ORU-ABA'),
  ('Carangas',             'ORU-CAR'),
  ('Sajama',               'ORU-SAJ'),
  ('Litoral',              'ORU-LIT'),
  ('Poopó',                'ORU-POO'),
  ('Pantaleón Dalence',    'ORU-DAL'),
  ('Ladislao Cabrera',     'ORU-CAB'),
  ('Atahuallpa',           'ORU-ATA'),
  ('Saucari',              'ORU-SAU'),
  ('Tomas Barrón',         'ORU-BAR'),
  ('Sur Carangas',         'ORU-SCA'),
  ('San Pedro de Totora',  'ORU-TOT'),
  ('Sebastián Pagador',    'ORU-PAG'),
  ('Puerto de Mejillones', 'ORU-MEJ'),
  ('Nor Carangas',         'ORU-NCA')
) AS p(nombre, codigo)
ON CONFLICT (codigo) DO UPDATE SET nombre = EXCLUDED.nombre;

-- MUNICIPIOS — CERCADO
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-CER')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Oruro','MUN-ORU-001'),('Caracollo','MUN-ORU-002'),('El Choro','MUN-ORU-003'),('Soracachi','MUN-ORU-004')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — ABAROA
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-ABA')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Challapata','MUN-ORU-005'),('Quillacas','MUN-ORU-006')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — CARANGAS
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-CAR')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Corque','MUN-ORU-007'),('Choquecota','MUN-ORU-008')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — SAJAMA
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-SAJ')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Curahuara de Carangas','MUN-ORU-009'),('Turco','MUN-ORU-010')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — LITORAL
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-LIT')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Huachacalla','MUN-ORU-011'),('Escara','MUN-ORU-012'),('Cruz de Machacamarca','MUN-ORU-013'),
        ('Yunguyo del Litoral','MUN-ORU-014'),('Esmeralda','MUN-ORU-015')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — POOPÓ
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-POO')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Poopó','MUN-ORU-016'),('Pazña','MUN-ORU-017'),('Antequera','MUN-ORU-018')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — PANTALEÓN DALENCE
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-DAL')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Huanuni','MUN-ORU-019'),('Machacamarca','MUN-ORU-020')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — LADISLAO CABRERA
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-CAB')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Salinas de Garci Mendoza','MUN-ORU-021'),('Pampa Aullagas','MUN-ORU-022')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — ATAHUALLPA (SABAYA)
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-ATA')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Sabaya','MUN-ORU-023'),('Coipasa','MUN-ORU-024'),('Chipaya','MUN-ORU-025')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — SAUCARI
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-SAU')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Toledo','MUN-ORU-026')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — TOMAS BARRÓN
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-BAR')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Eucaliptus','MUN-ORU-027')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — SUR CARANGAS
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-SCA')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Santiago de Andamarca','MUN-ORU-028'),('Belén de Andamarca','MUN-ORU-029')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — SAN PEDRO DE TOTORA
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-TOT')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('San Pedro de Totora','MUN-ORU-030')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — SEBASTIÁN PAGADOR
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-PAG')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Santiago de Huari','MUN-ORU-031')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — PUERTO DE MEJILLONES
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-MEJ')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('La Rivera','MUN-ORU-032'),('Todos Santos','MUN-ORU-033'),('Carangas','MUN-ORU-034')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- MUNICIPIOS — NOR CARANGAS
WITH pv AS (SELECT id FROM public.provincias WHERE codigo='ORU-NCA')
INSERT INTO public.municipios (nombre,codigo,provincia_id) SELECT m.n,m.c,pv.id FROM pv,
(VALUES ('Huayllamarca','MUN-ORU-035')) AS m(n,c)
ON CONFLICT (codigo) DO UPDATE SET nombre=EXCLUDED.nombre;

-- ============================================================
-- PASO 11: CIRCUNSCRIPCIONES C-29 a C-32
-- ============================================================
WITH dpto AS (SELECT id FROM public.departamentos WHERE codigo='ORU')
INSERT INTO public.circunscripciones (codigo, nombre, descripcion, departamento_id)
SELECT c.codigo, c.nombre, c.descripcion, dpto.id FROM dpto,
(VALUES
  ('C-29','Circunscripción 29','Zona Sur y Este del municipio Oruro capital. Área urbana.'),
  ('C-30','Circunscripción 30','Zona Norte y Centro del municipio Oruro capital. Área urbana.'),
  ('C-31','Circunscripción 31','Cercado rural + Tomas Barrón, Sajama, Atahuallpa, Litoral, Mejillones, Nor Carangas, San Pedro de Totora, Saucari.'),
  ('C-32','Circunscripción 32','Pantaleón Dalence, Poopó, Abaroa, Sebastián Pagador, Ladislao Cabrera, Carangas, Sur Carangas.')
) AS c(codigo, nombre, descripcion)
ON CONFLICT (codigo) DO NOTHING;

-- Oruro capital → C-29 (parcial Sur/Este)
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial, zona_descripcion)
SELECT m.id, c.id, TRUE, 'Zona Sur y Este'
FROM public.municipios m, public.circunscripciones c
WHERE m.codigo='MUN-ORU-001' AND c.codigo='C-29'
ON CONFLICT DO NOTHING;

-- Oruro capital → C-30 (parcial Norte/Centro)
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial, zona_descripcion)
SELECT m.id, c.id, TRUE, 'Zona Norte y Centro'
FROM public.municipios m, public.circunscripciones c
WHERE m.codigo='MUN-ORU-001' AND c.codigo='C-30'
ON CONFLICT DO NOTHING;

-- C-31: Municipios rurales norte/occidente
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial)
SELECT m.id, c.id, FALSE FROM public.municipios m, public.circunscripciones c
WHERE c.codigo='C-31' AND m.codigo IN (
  'MUN-ORU-002','MUN-ORU-003','MUN-ORU-004', -- Cercado rural
  'MUN-ORU-009','MUN-ORU-010',                -- Sajama
  'MUN-ORU-011','MUN-ORU-012','MUN-ORU-013','MUN-ORU-014','MUN-ORU-015', -- Litoral
  'MUN-ORU-023','MUN-ORU-024','MUN-ORU-025', -- Atahuallpa
  'MUN-ORU-026',                              -- Saucari
  'MUN-ORU-027',                              -- Tomas Barrón
  'MUN-ORU-030',                              -- San Pedro de Totora
  'MUN-ORU-032','MUN-ORU-033','MUN-ORU-034', -- Puerto de Mejillones
  'MUN-ORU-035'                               -- Nor Carangas
) ON CONFLICT DO NOTHING;

-- C-32: Provincias sur y centro
INSERT INTO public.municipio_circunscripcion (municipio_id, circunscripcion_id, es_parcial)
SELECT m.id, c.id, FALSE FROM public.municipios m, public.circunscripciones c
WHERE c.codigo='C-32' AND m.codigo IN (
  'MUN-ORU-005','MUN-ORU-006',               -- Abaroa
  'MUN-ORU-007','MUN-ORU-008',               -- Carangas
  'MUN-ORU-016','MUN-ORU-017','MUN-ORU-018', -- Poopó
  'MUN-ORU-019','MUN-ORU-020',               -- Pantaleón Dalence
  'MUN-ORU-021','MUN-ORU-022',               -- Ladislao Cabrera
  'MUN-ORU-028','MUN-ORU-029',               -- Sur Carangas
  'MUN-ORU-031'                              -- Sebastián Pagador
) ON CONFLICT DO NOTHING;

-- ============================================================
-- PASO 12: VISTAS
-- ============================================================

-- Resumen por municipio
CREATE OR REPLACE VIEW public.resumen_por_municipio AS
SELECT
    m.id AS municipio_id, m.nombre AS municipio, p.nombre AS provincia,
    COUNT(DISTINCT ms.id) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COUNT(DISTINCT ms.id) - COUNT(DISTINCT rm.mesa_id) AS mesas_pendientes,
    COALESCE(SUM(rm.votos_jachajakisa),0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria),0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos),0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos),0) AS total_nulos,
    COALESCE(SUM(rm.total_votos),0) AS total_votos,
    CASE WHEN COALESCE(SUM(rm.votos_jachajakisa+rm.votos_patria),0)=0 THEN 0
         ELSE ROUND(SUM(rm.votos_jachajakisa)::DECIMAL/NULLIF(SUM(rm.votos_jachajakisa+rm.votos_patria),0)*100,2) END AS pct_jachajakisa,
    CASE WHEN COALESCE(SUM(rm.votos_jachajakisa+rm.votos_patria),0)=0 THEN 0
         ELSE ROUND(SUM(rm.votos_patria)::DECIMAL/NULLIF(SUM(rm.votos_jachajakisa+rm.votos_patria),0)*100,2) END AS pct_patria
FROM public.municipios m
LEFT JOIN public.provincias p ON p.id=m.provincia_id
LEFT JOIN public.zonas z ON z.municipio_id=m.id
LEFT JOIN public.recintos r ON r.zona_id=z.id
LEFT JOIN public.mesas ms ON ms.recinto_id=r.id
LEFT JOIN public.resultados_mesa rm ON rm.mesa_id=ms.id
GROUP BY m.id, m.nombre, p.nombre;

-- Resumen global
CREATE OR REPLACE VIEW public.resumen_global AS
SELECT
    (SELECT COUNT(*) FROM public.mesas WHERE activa=TRUE) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COALESCE(SUM(rm.votos_jachajakisa),0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria),0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos),0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos),0) AS total_nulos,
    COALESCE(SUM(rm.total_votos),0) AS total_votos,
    CASE WHEN COALESCE(SUM(rm.votos_jachajakisa+rm.votos_patria),0)=0 THEN 0
         ELSE ROUND(SUM(rm.votos_jachajakisa)::DECIMAL/SUM(rm.votos_jachajakisa+rm.votos_patria)*100,2) END AS pct_jachajakisa,
    CASE WHEN COALESCE(SUM(rm.votos_jachajakisa+rm.votos_patria),0)=0 THEN 0
         ELSE ROUND(SUM(rm.votos_patria)::DECIMAL/SUM(rm.votos_jachajakisa+rm.votos_patria)*100,2) END AS pct_patria
FROM public.resultados_mesa rm WHERE rm.estado != 'observado';

-- Municipios con circunscripción
CREATE OR REPLACE VIEW public.municipios_con_circunscripcion AS
SELECT
    m.id AS municipio_id, m.nombre AS municipio, m.codigo AS municipio_codigo,
    p.nombre AS provincia, p.codigo AS provincia_codigo,
    c.codigo AS circunscripcion, c.nombre AS circunscripcion_nombre,
    mc.es_parcial, mc.zona_descripcion
FROM public.municipios m
JOIN public.provincias p ON p.id=m.provincia_id
LEFT JOIN public.municipio_circunscripcion mc ON mc.municipio_id=m.id
LEFT JOIN public.circunscripciones c ON c.id=mc.circunscripcion_id
ORDER BY c.codigo, p.nombre, m.nombre;

-- Resumen por circunscripción
CREATE OR REPLACE VIEW public.resumen_por_circunscripcion AS
SELECT
    c.codigo AS circunscripcion, c.nombre AS circunscripcion_nombre,
    COUNT(DISTINCT ms.id) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COALESCE(SUM(rm.votos_jachajakisa),0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria),0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos),0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos),0) AS total_nulos,
    COALESCE(SUM(rm.total_votos),0) AS total_votos,
    CASE WHEN COALESCE(SUM(rm.votos_jachajakisa+rm.votos_patria),0)=0 THEN 0
         ELSE ROUND(SUM(rm.votos_jachajakisa)::DECIMAL/NULLIF(SUM(rm.votos_jachajakisa+rm.votos_patria),0)*100,2) END AS pct_jachajakisa,
    CASE WHEN COALESCE(SUM(rm.votos_jachajakisa+rm.votos_patria),0)=0 THEN 0
         ELSE ROUND(SUM(rm.votos_patria)::DECIMAL/NULLIF(SUM(rm.votos_jachajakisa+rm.votos_patria),0)*100,2) END AS pct_patria
FROM public.circunscripciones c
LEFT JOIN public.municipio_circunscripcion mc ON mc.circunscripcion_id=c.id
LEFT JOIN public.municipios mu ON mu.id=mc.municipio_id
LEFT JOIN public.zonas z ON z.municipio_id=mu.id
LEFT JOIN public.recintos r ON r.zona_id=z.id
LEFT JOIN public.mesas ms ON ms.recinto_id=r.id
LEFT JOIN public.resultados_mesa rm ON rm.mesa_id=ms.id
GROUP BY c.id, c.codigo, c.nombre ORDER BY c.codigo;

-- ============================================================
-- PASO 13: RLS (Row Level Security)
-- ============================================================
ALTER TABLE public.usuarios              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.militantes            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resultados_mesa       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.actividad_militante   ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.documentos            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.auditoria_log         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mesas                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recintos              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.zonas                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.municipios            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.departamentos         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.provincias            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roles                 ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.elecciones            ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circunscripciones     ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.municipio_circunscripcion ENABLE ROW LEVEL SECURITY;

-- Tablas de referencia: lectura libre para autenticados
CREATE POLICY "read_departamentos"  ON public.departamentos  FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_provincias"     ON public.provincias     FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_municipios"     ON public.municipios     FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_zonas"          ON public.zonas          FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_recintos"       ON public.recintos       FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_mesas"          ON public.mesas          FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_roles"          ON public.roles          FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_elecciones"     ON public.elecciones     FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_circunscripciones" ON public.circunscripciones FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "read_muni_circ"      ON public.municipio_circunscripcion FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "admin_write_mesas"   ON public.mesas          FOR ALL USING (public.get_user_rol()='superadmin');

-- Usuarios
CREATE POLICY "usuarios_select" ON public.usuarios FOR SELECT USING (
    id=auth.uid() OR public.get_user_rol() IN ('superadmin','auditor','coordinador_dpto')
    OR (public.get_user_rol()='coordinador_muni' AND municipio_id=public.get_user_municipio())
);
CREATE POLICY "usuarios_insert" ON public.usuarios FOR INSERT WITH CHECK (public.get_user_rol() IN ('superadmin','coordinador_dpto'));
CREATE POLICY "usuarios_update" ON public.usuarios FOR UPDATE USING (public.get_user_rol()='superadmin');

-- Militantes
CREATE POLICY "militantes_select" ON public.militantes FOR SELECT USING (
    public.get_user_rol() IN ('superadmin','auditor','coordinador_dpto')
    OR (public.get_user_rol() IN ('coordinador_muni','capturista') AND municipio_id=public.get_user_municipio())
    OR (public.get_user_rol()='militante' AND registrado_por=auth.uid())
);
CREATE POLICY "militantes_insert" ON public.militantes FOR INSERT WITH CHECK (
    public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
);
CREATE POLICY "militantes_update" ON public.militantes FOR UPDATE USING (
    public.get_user_rol() IN ('superadmin','coordinador_dpto')
    OR (public.get_user_rol()='coordinador_muni' AND municipio_id=public.get_user_municipio())
);

-- Resultados
CREATE POLICY "resultados_select" ON public.resultados_mesa FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "resultados_insert" ON public.resultados_mesa FOR INSERT WITH CHECK (
    public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
);
CREATE POLICY "resultados_update" ON public.resultados_mesa FOR UPDATE USING (
    public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni')
);

-- Auditoría
CREATE POLICY "auditoria_select" ON public.auditoria_log FOR SELECT USING (public.get_user_rol() IN ('superadmin','auditor'));
CREATE POLICY "auditoria_insert" ON public.auditoria_log FOR INSERT WITH CHECK (TRUE);

-- Documentos y actividad
CREATE POLICY "documentos_select" ON public.documentos FOR SELECT USING (
    public.get_user_rol() IN ('superadmin','auditor','coordinador_dpto')
    OR (public.get_user_rol() IN ('coordinador_muni','capturista') AND militante_id IN (
        SELECT id FROM public.militantes WHERE municipio_id=public.get_user_municipio()
    ))
);
CREATE POLICY "documentos_insert" ON public.documentos FOR INSERT WITH CHECK (
    public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
);
CREATE POLICY "actividad_select" ON public.actividad_militante FOR SELECT USING (auth.role()='authenticated');
CREATE POLICY "actividad_insert" ON public.actividad_militante FOR INSERT WITH CHECK (
    public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
);

-- ============================================================
-- VERIFICACIÓN FINAL
-- ============================================================
DO $$
DECLARE n_prov INT; n_muni INT; n_circ INT; n_rel INT;
BEGIN
    SELECT COUNT(*) INTO n_prov FROM public.provincias;
    SELECT COUNT(*) INTO n_muni FROM public.municipios;
    SELECT COUNT(*) INTO n_circ FROM public.circunscripciones;
    SELECT COUNT(*) INTO n_rel  FROM public.municipio_circunscripcion;
    RAISE NOTICE '✅ Provincias: % | Municipios: % | Circunscripciones: % | Relaciones: %', n_prov, n_muni, n_circ, n_rel;
END $$;
