-- ============================================================
-- GOBERNACION 2026 — SCHEMA CORE
-- Jerarquía territorial + roles + usuarios
-- ============================================================

-- Extensiones necesarias
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================================
-- ROLES DEL SISTEMA
-- ============================================================
CREATE TABLE IF NOT EXISTS public.roles (
    id          SERIAL PRIMARY KEY,
    nombre      TEXT NOT NULL UNIQUE,
    descripcion TEXT,
    nivel       INT NOT NULL DEFAULT 0  -- mayor = más permisos
);

INSERT INTO public.roles (nombre, descripcion, nivel) VALUES
  ('superadmin',        'Acceso total al sistema',                   100),
  ('coordinador_dpto',  'Coordinador a nivel de departamento',        80),
  ('coordinador_muni',  'Coordinador a nivel de municipio',           60),
  ('capturista',        'Solo puede registrar y cargar datos',        40),
  ('auditor',           'Lectura total, sin escritura',               50),
  ('militante',         'Solo puede ver su propio perfil',            10)
ON CONFLICT (nombre) DO NOTHING;

-- ============================================================
-- JERARQUÍA TERRITORIAL
-- ============================================================

CREATE TABLE IF NOT EXISTS public.departamentos (
    id      SERIAL PRIMARY KEY,
    nombre  TEXT NOT NULL UNIQUE,
    codigo  TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS public.provincias (
    id               SERIAL PRIMARY KEY,
    nombre           TEXT NOT NULL,
    codigo           TEXT NOT NULL UNIQUE,
    departamento_id  INT NOT NULL REFERENCES public.departamentos(id) ON DELETE CASCADE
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
    id       SERIAL PRIMARY KEY,
    nombre   TEXT NOT NULL,
    direccion TEXT,
    zona_id  INT NOT NULL REFERENCES public.zonas(id) ON DELETE CASCADE,
    lat      DECIMAL(10,8),
    lon      DECIMAL(11,8)
);

CREATE TABLE IF NOT EXISTS public.mesas (
    id          SERIAL PRIMARY KEY,
    numero      TEXT NOT NULL,
    recinto_id  INT NOT NULL REFERENCES public.recintos(id) ON DELETE CASCADE,
    total_habilitados INT DEFAULT 0,
    activa      BOOLEAN DEFAULT TRUE,
    UNIQUE(numero, recinto_id)
);

-- ============================================================
-- USUARIOS DEL SISTEMA (vinculado a Supabase Auth)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.usuarios (
    id           UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    nombre       TEXT NOT NULL,
    apellido     TEXT NOT NULL,
    ci           TEXT UNIQUE,
    telefono     TEXT,
    email        TEXT,
    rol_id       INT NOT NULL REFERENCES public.roles(id),
    municipio_id INT REFERENCES public.municipios(id),  -- NULL = acceso a toda la jerarquía superior
    activo       BOOLEAN DEFAULT TRUE,
    created_at   TIMESTAMPTZ DEFAULT NOW(),
    updated_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- DATOS DE ORURO — Departamento y sus 16 provincias
-- ============================================================
INSERT INTO public.departamentos (nombre, codigo) VALUES ('Oruro', 'ORU')
ON CONFLICT (codigo) DO NOTHING;

-- Las 16 provincias de Oruro
WITH dpto AS (SELECT id FROM public.departamentos WHERE codigo = 'ORU')
INSERT INTO public.provincias (nombre, codigo, departamento_id)
SELECT p.nombre, p.codigo, dpto.id FROM dpto, (VALUES
  ('Cercado',          'ORU-CER'),
  ('Carangas',         'ORU-CAR'),
  ('Sajama',           'ORU-SAJ'),
  ('Litoral',          'ORU-LIT'),
  ('Poopó',            'ORU-POO'),
  ('Pantaleón Dalence','ORU-DAL'),
  ('Ladislao Cabrera', 'ORU-CAB'),
  ('Avaroa',           'ORU-AVA'),
  ('Sebastián Pagador','ORU-PAG'),
  ('Nor Carangas',     'ORU-NCA'),
  ('Sud Carangas',     'ORU-SCA'),
  ('Saucari',          'ORU-SAU'),
  ('Tomás Barrón',     'ORU-BAR'),
  ('Puerto de Mejillones','ORU-MEJ'),
  ('San Pedro de Totora','ORU-TOT'),
  ('Eduardo Avaroa',   'ORU-EAV')
) AS p(nombre, codigo)
ON CONFLICT (codigo) DO NOTHING;

-- Índices de rendimiento
CREATE INDEX IF NOT EXISTS idx_provincias_dpto     ON public.provincias(departamento_id);
CREATE INDEX IF NOT EXISTS idx_municipios_prov     ON public.municipios(provincia_id);
CREATE INDEX IF NOT EXISTS idx_zonas_muni          ON public.zonas(municipio_id);
CREATE INDEX IF NOT EXISTS idx_recintos_zona       ON public.recintos(zona_id);
CREATE INDEX IF NOT EXISTS idx_mesas_recinto       ON public.mesas(recinto_id);
CREATE INDEX IF NOT EXISTS idx_usuarios_rol        ON public.usuarios(rol_id);
CREATE INDEX IF NOT EXISTS idx_usuarios_municipio  ON public.usuarios(municipio_id);
