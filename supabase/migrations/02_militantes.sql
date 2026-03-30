-- ============================================================
-- GOBERNACION 2026 — MILITANTES Y REGISTRO
-- Registro completo de militantes del partido JACHAJAKISA
-- ============================================================

CREATE TYPE public.estado_militante AS ENUM (
    'activo', 'inactivo', 'suspendido', 'candidato'
);

-- ============================================================
-- MILITANTES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.militantes (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    -- Datos personales
    nombre          TEXT NOT NULL,
    apellido_paterno TEXT NOT NULL,
    apellido_materno TEXT,
    ci              TEXT NOT NULL UNIQUE,
    fecha_nacimiento DATE,
    genero          TEXT CHECK (genero IN ('M','F','O')),
    telefono        TEXT,
    email           TEXT,
    direccion       TEXT,
    -- Ubicación
    municipio_id    INT REFERENCES public.municipios(id),
    zona_id         INT REFERENCES public.zonas(id),
    recinto_id      INT REFERENCES public.recintos(id),
    mesa_id         INT REFERENCES public.mesas(id),
    -- Partido
    numero_carnet   TEXT UNIQUE,         -- generado automáticamente
    fecha_afiliacion DATE DEFAULT CURRENT_DATE,
    cargo_interno   TEXT,                -- ej: "vocal", "dirigente", "asesor"
    estado          public.estado_militante DEFAULT 'activo',
    -- Archivos (Storage de Supabase)
    foto_url        TEXT,
    ci_url          TEXT,                -- foto de la cédula
    -- Metadatos
    registrado_por  UUID REFERENCES public.usuarios(id),
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- HISTORIAL DE ACTIVIDAD DE MILITANTES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.actividad_militante (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    militante_id  UUID NOT NULL REFERENCES public.militantes(id) ON DELETE CASCADE,
    tipo          TEXT NOT NULL,  -- 'asistencia', 'capacitacion', 'reunion', 'campaña'
    descripcion   TEXT,
    fecha         TIMESTAMPTZ DEFAULT NOW(),
    registrado_por UUID REFERENCES public.usuarios(id)
);

-- ============================================================
-- DOCUMENTOS (referencia a Supabase Storage)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.documentos (
    id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    militante_id  UUID REFERENCES public.militantes(id) ON DELETE CASCADE,
    tipo          TEXT NOT NULL,  -- 'foto', 'ci', 'acta', 'carnet'
    nombre        TEXT NOT NULL,
    url           TEXT NOT NULL,
    bucket        TEXT NOT NULL DEFAULT 'gobernacion-docs',
    created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- FUNCIÓN: Generar número de carnet único automático
-- Formato: JACH-YYYY-NNNNNN
-- ============================================================
CREATE OR REPLACE FUNCTION public.generar_numero_carnet()
RETURNS TRIGGER AS $$
DECLARE
    anio TEXT;
    seq  INT;
    nuevo_carnet TEXT;
BEGIN
    anio := TO_CHAR(NOW(), 'YYYY');
    SELECT COALESCE(MAX(CAST(SUBSTRING(numero_carnet FROM 10) AS INT)), 0) + 1
    INTO seq
    FROM public.militantes
    WHERE numero_carnet LIKE 'JACH-' || anio || '-%';

    nuevo_carnet := 'JACH-' || anio || '-' || LPAD(seq::TEXT, 6, '0');
    NEW.numero_carnet := nuevo_carnet;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_generar_carnet
    BEFORE INSERT ON public.militantes
    FOR EACH ROW
    WHEN (NEW.numero_carnet IS NULL)
    EXECUTE FUNCTION public.generar_numero_carnet();

-- Función auto-update de updated_at
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at := NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_militantes_updated_at
    BEFORE UPDATE ON public.militantes
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TRIGGER trigger_usuarios_updated_at
    BEFORE UPDATE ON public.usuarios
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================
-- ÍNDICES DE RENDIMIENTO
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_militantes_ci         ON public.militantes(ci);
CREATE INDEX IF NOT EXISTS idx_militantes_municipio  ON public.militantes(municipio_id);
CREATE INDEX IF NOT EXISTS idx_militantes_estado     ON public.militantes(estado);
CREATE INDEX IF NOT EXISTS idx_militantes_carnet     ON public.militantes(numero_carnet);
CREATE INDEX IF NOT EXISTS idx_militantes_nombre     ON public.militantes(apellido_paterno, nombre);
CREATE INDEX IF NOT EXISTS idx_actividad_militante   ON public.actividad_militante(militante_id);
CREATE INDEX IF NOT EXISTS idx_documentos_militante  ON public.documentos(militante_id);
