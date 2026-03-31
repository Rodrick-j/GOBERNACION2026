-- ============================================================
-- GOBERNACION 2026 — CONTROL ELECTORAL
-- Resultados por mesa: JACHAJAKISA vs PATRIA-ORURO
-- ============================================================

-- ============================================================
-- ELECCIONES
-- ============================================================
CREATE TABLE IF NOT EXISTS public.elecciones (
    id          SERIAL PRIMARY KEY,
    nombre      TEXT NOT NULL,
    fecha       DATE NOT NULL,
    tipo        TEXT NOT NULL,  -- 'gobernacion', 'asamblea', 'municipal'
    activa      BOOLEAN DEFAULT TRUE,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.elecciones (nombre, fecha, tipo) VALUES
  ('Elecciones Subnacionales 2026', '2026-03-29', 'gobernacion')
ON CONFLICT DO NOTHING;

-- ============================================================
-- RESULTADOS POR MESA
-- Solo 2 partidos + blancos + nulos
-- ============================================================
CREATE TABLE IF NOT EXISTS public.resultados_mesa (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    eleccion_id     INT NOT NULL REFERENCES public.elecciones(id),
    mesa_id         INT NOT NULL REFERENCES public.mesas(id),
    -- Votos por partido
    votos_jachajakisa  INT NOT NULL DEFAULT 0 CHECK (votos_jachajakisa >= 0),
    votos_patria       INT NOT NULL DEFAULT 0 CHECK (votos_patria >= 0),
    votos_blancos      INT NOT NULL DEFAULT 0 CHECK (votos_blancos >= 0),
    votos_nulos        INT NOT NULL DEFAULT 0 CHECK (votos_nulos >= 0),
    -- Totales calculados
    total_votos        INT GENERATED ALWAYS AS (
        votos_jachajakisa + votos_patria + votos_blancos + votos_nulos
    ) STORED,
    -- Estado del acta
    acta_url           TEXT,         -- foto del acta en Storage
    estado             TEXT NOT NULL DEFAULT 'pendiente'
                       CHECK (estado IN ('pendiente','cargado','verificado','observado')),
    observacion        TEXT,
    -- Auditoría
    cargado_por        UUID REFERENCES public.usuarios(id),
    verificado_por     UUID REFERENCES public.usuarios(id),
    created_at         TIMESTAMPTZ DEFAULT NOW(),
    updated_at         TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(eleccion_id, mesa_id)
);

-- ============================================================
-- VISTA RESUMEN POR MUNICIPIO (para el dashboard en tiempo real)
-- ============================================================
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

-- ============================================================
-- VISTA RESUMEN GLOBAL (totales del departamento)
-- ============================================================
CREATE OR REPLACE VIEW public.resumen_global AS
SELECT
    (SELECT COUNT(*) FROM public.mesas WHERE activa = TRUE) AS total_mesas,
    COUNT(DISTINCT rm.mesa_id) AS mesas_reportadas,
    COALESCE(SUM(rm.votos_jachajakisa), 0) AS total_jachajakisa,
    COALESCE(SUM(rm.votos_patria), 0) AS total_patria,
    COALESCE(SUM(rm.votos_blancos), 0) AS total_blancos,
    COALESCE(SUM(rm.votos_nulos), 0) AS total_nulos,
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

-- ============================================================
-- AUDIT LOG — Inmutable, registra TODA acción crítica
-- ============================================================
CREATE TABLE IF NOT EXISTS public.auditoria_log (
    id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    tabla        TEXT NOT NULL,
    operacion    TEXT NOT NULL CHECK (operacion IN ('INSERT','UPDATE','DELETE')),
    registro_id  TEXT NOT NULL,
    datos_antes  JSONB,
    datos_despues JSONB,
    usuario_id   UUID,
    ip_address   TEXT,
    created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- Trigger de auditoría para resultados_mesa
CREATE OR REPLACE FUNCTION public.fn_audit_resultados()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public.auditoria_log(tabla, operacion, registro_id, datos_despues, usuario_id)
        VALUES('resultados_mesa', 'INSERT', NEW.id::TEXT, to_jsonb(NEW), NEW.cargado_por);
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO public.auditoria_log(tabla, operacion, registro_id, datos_antes, datos_despues, usuario_id)
        VALUES('resultados_mesa', 'UPDATE', NEW.id::TEXT, to_jsonb(OLD), to_jsonb(NEW), NEW.cargado_por);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER trigger_audit_resultados
    AFTER INSERT OR UPDATE ON public.resultados_mesa
    FOR EACH ROW EXECUTE FUNCTION public.fn_audit_resultados();

-- Trigger updated_at en resultados
CREATE TRIGGER trigger_resultados_updated_at
    BEFORE UPDATE ON public.resultados_mesa
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================
-- ÍNDICES DE RENDIMIENTO
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_resultados_mesa       ON public.resultados_mesa(mesa_id);
CREATE INDEX IF NOT EXISTS idx_resultados_eleccion   ON public.resultados_mesa(eleccion_id);
CREATE INDEX IF NOT EXISTS idx_resultados_estado     ON public.resultados_mesa(estado);
CREATE INDEX IF NOT EXISTS idx_auditoria_tabla       ON public.auditoria_log(tabla, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_auditoria_usuario     ON public.auditoria_log(usuario_id);
