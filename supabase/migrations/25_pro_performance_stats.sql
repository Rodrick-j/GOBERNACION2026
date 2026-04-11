-- ============================================================
-- 25: PRO PERFORMANCE STATS (TABLAS DE CACHÉ + TRIGGERS)
-- Optimización para carga masiva el día de la elección
-- ============================================================

-- 1. TABLA DE ESTADÍSTICAS GLOBALES
CREATE TABLE IF NOT EXISTS public.stats_global (
    id                  INT PRIMARY KEY DEFAULT 1,
    total_mesas         INT DEFAULT 0,
    mesas_reportadas    INT DEFAULT 0,
    votos_jachajakisa   INT DEFAULT 0,
    votos_patria        INT DEFAULT 0,
    votos_blancos       INT DEFAULT 0,
    votos_nulos         INT DEFAULT 0,
    total_votos         INT DEFAULT 0,
    papeletas_no_utilizadas INT DEFAULT 0,
    updated_at          TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT one_row CHECK (id = 1)
);

-- 2. TABLA DE ESTADÍSTICAS POR MUNICIPIO
CREATE TABLE IF NOT EXISTS public.stats_municipios (
    municipio_id        INT PRIMARY KEY REFERENCES public.municipios(id),
    total_mesas         INT DEFAULT 0,
    mesas_reportadas    INT DEFAULT 0,
    votos_jachajakisa   INT DEFAULT 0,
    votos_patria        INT DEFAULT 0,
    votos_blancos       INT DEFAULT 0,
    votos_nulos         INT DEFAULT 0,
    total_votos         INT DEFAULT 0,
    papeletas_no_utilizadas INT DEFAULT 0,
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

-- 3. TABLA DE ESTADÍSTICAS POR RECINTO
CREATE TABLE IF NOT EXISTS public.stats_recintos (
    recinto_id          INT PRIMARY KEY REFERENCES public.recintos(id),
    total_mesas         INT DEFAULT 0,
    mesas_reportadas    INT DEFAULT 0,
    votos_jachajakisa   INT DEFAULT 0,
    votos_patria        INT DEFAULT 0,
    votos_blancos       INT DEFAULT 0,
    votos_nulos         INT DEFAULT 0,
    total_votos         INT DEFAULT 0,
    papeletas_no_utilizadas INT DEFAULT 0,
    tendencia           TEXT DEFAULT 'SIN DATOS',
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

-- Habilitar RLS en las tablas de stats (Lectura pública analítica)
ALTER TABLE public.stats_global ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stats_municipios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stats_recintos ENABLE ROW LEVEL SECURITY;

CREATE POLICY "public_read_stats_global" ON public.stats_global FOR SELECT USING (true);
CREATE POLICY "public_read_stats_municipios" ON public.stats_municipios FOR SELECT USING (true);
CREATE POLICY "public_read_stats_recintos" ON public.stats_recintos FOR SELECT USING (true);

-- ============================================================
-- FUNCIONES DE ACTUALIZACIÓN (TRIGGERS)
-- ============================================================

CREATE OR REPLACE FUNCTION public.fn_refresh_stats_on_result()
RETURNS TRIGGER AS $$
DECLARE
    curr_recinto_id INT;
    curr_municipio_id INT;
    v_jach INT; v_patria INT; v_blancos INT; v_nulos INT; v_papeletas INT;
    v_diff_jach INT; v_diff_patria INT; v_diff_blancos INT; v_diff_nulos INT; v_diff_papeletas INT;
    v_diff_reportada INT := 0;
BEGIN
    -- 1. Identificar Recinto y Municipio
    SELECT r.id, z.municipio_id INTO curr_recinto_id, curr_municipio_id
    FROM public.mesas m
    JOIN public.recintos r ON r.id = m.recinto_id
    JOIN public.zonas z ON z.id = r.zona_id
    WHERE m.id = COALESCE(NEW.mesa_id, OLD.mesa_id);

    -- 2. Calcular Diferencias
    IF (TG_OP = 'INSERT') THEN
        v_diff_jach := NEW.votos_jachajakisa;
        v_diff_patria := NEW.votos_patria;
        v_diff_blancos := NEW.votos_blancos;
        v_diff_nulos := NEW.votos_nulos;
        v_diff_papeletas := NEW.papeletas_no_utilizadas;
        v_diff_reportada := 1;
    ELSIF (TG_OP = 'UPDATE') THEN
        v_diff_jach := NEW.votos_jachajakisa - OLD.votos_jachajakisa;
        v_diff_patria := NEW.votos_patria - OLD.votos_patria;
        v_diff_blancos := NEW.votos_blancos - OLD.votos_blancos;
        v_diff_nulos := NEW.votos_nulos - OLD.votos_nulos;
        v_diff_papeletas := NEW.papeletas_no_utilizadas - OLD.papeletas_no_utilizadas;
        -- Si estaba observado y pasa a cargado (o viceversa), esto podría cambiar, pero simplificamos a que si hay record, cuenta como reportada.
    ELSIF (TG_OP = 'DELETE') THEN
        v_diff_jach := -OLD.votos_jachajakisa;
        v_diff_patria := -OLD.votos_patria;
        v_diff_blancos := -OLD.votos_blancos;
        v_diff_nulos := -OLD.votos_nulos;
        v_diff_papeletas := -OLD.papeletas_no_utilizadas;
        v_diff_reportada := -1;
    END IF;

    -- 3. Actualizar Global
    UPDATE public.stats_global SET
        votos_jachajakisa = votos_jachajakisa + v_diff_jach,
        votos_patria = votos_patria + v_diff_patria,
        votos_blancos = votos_blancos + v_diff_blancos,
        votos_nulos = votos_nulos + v_diff_nulos,
        total_votos = total_votos + v_diff_jach + v_diff_patria + v_diff_blancos + v_diff_nulos,
        papeletas_no_utilizadas = papeletas_no_utilizadas + v_diff_papeletas,
        mesas_reportadas = mesas_reportadas + v_diff_reportada,
        updated_at = NOW()
    WHERE id = 1;

    -- 4. Actualizar Municipio
    INSERT INTO public.stats_municipios (municipio_id, votos_jachajakisa, votos_patria, votos_blancos, votos_nulos, total_votos, papeletas_no_utilizadas, mesas_reportadas, updated_at)
    VALUES (curr_municipio_id, COALESCE(v_diff_jach,0), COALESCE(v_diff_patria,0), COALESCE(v_diff_blancos,0), COALESCE(v_diff_nulos,0), (COALESCE(v_diff_jach,0)+COALESCE(v_diff_patria,0)+COALESCE(v_diff_blancos,0)+COALESCE(v_diff_nulos,0)), COALESCE(v_diff_papeletas,0), COALESCE(v_diff_reportada,0), NOW())
    ON CONFLICT (municipio_id) DO UPDATE SET
        votos_jachajakisa = stats_municipios.votos_jachajakisa + EXCLUDED.votos_jachajakisa,
        votos_patria = stats_municipios.votos_patria + EXCLUDED.votos_patria,
        votos_blancos = stats_municipios.votos_blancos + EXCLUDED.votos_blancos,
        votos_nulos = stats_municipios.votos_nulos + EXCLUDED.votos_nulos,
        total_votos = stats_municipios.total_votos + EXCLUDED.total_votos,
        papeletas_no_utilizadas = stats_municipios.papeletas_no_utilizadas + EXCLUDED.papeletas_no_utilizadas,
        mesas_reportadas = stats_municipios.mesas_reportadas + EXCLUDED.mesas_reportadas,
        updated_at = NOW();

    -- 5. Actualizar Recinto
    INSERT INTO public.stats_recintos (recinto_id, votos_jachajakisa, votos_patria, votos_blancos, votos_nulos, total_votos, papeletas_no_utilizadas, mesas_reportadas, updated_at)
    VALUES (curr_recinto_id, COALESCE(v_diff_jach,0), COALESCE(v_diff_patria,0), COALESCE(v_diff_blancos,0), COALESCE(v_diff_nulos,0), (COALESCE(v_diff_jach,0)+COALESCE(v_diff_patria,0)+COALESCE(v_diff_blancos,0)+COALESCE(v_diff_nulos,0)), COALESCE(v_diff_papeletas,0), COALESCE(v_diff_reportada,0), NOW())
    ON CONFLICT (recinto_id) DO UPDATE SET
        votos_jachajakisa = stats_recintos.votos_jachajakisa + EXCLUDED.votos_jachajakisa,
        votos_patria = stats_recintos.votos_patria + EXCLUDED.votos_patria,
        votos_blancos = stats_recintos.votos_blancos + EXCLUDED.votos_blancos,
        votos_nulos = stats_recintos.votos_nulos + EXCLUDED.votos_nulos,
        total_votos = stats_recintos.total_votos + EXCLUDED.total_votos,
        papeletas_no_utilizadas = stats_recintos.papeletas_no_utilizadas + EXCLUDED.papeletas_no_utilizadas,
        mesas_reportadas = stats_recintos.mesas_reportadas + EXCLUDED.mesas_reportadas,
        updated_at = NOW();
    
    -- Actualizar Tendencia en Recinto
    UPDATE public.stats_recintos SET
        tendencia = CASE 
            WHEN votos_jachajakisa > votos_patria THEN 'JACHAJAKISA'
            WHEN votos_patria > votos_jachajakisa THEN 'PATRIA-ORURO'
            WHEN total_votos > 0 THEN 'EMPATE'
            ELSE 'SIN DATOS'
        END
    WHERE recinto_id = curr_recinto_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger principal
DROP TRIGGER IF EXISTS tr_refresh_stats ON public.resultados_mesa;
CREATE TRIGGER tr_refresh_stats
AFTER INSERT OR UPDATE OR DELETE ON public.resultados_mesa
FOR EACH ROW EXECUTE FUNCTION public.fn_refresh_stats_on_result();

-- ============================================================
-- FUNCIÓN DE INICIALIZACIÓN / RECALCULO
-- ============================================================

CREATE OR REPLACE FUNCTION public.recalculate_all_stats()
RETURNS VOID AS $$
BEGIN
    -- Limpiar tablas
    DELETE FROM public.stats_global;
    DELETE FROM public.stats_municipios;
    DELETE FROM public.stats_recintos;

    -- 1. Inicializar Global
    INSERT INTO public.stats_global (id, total_mesas, mesas_reportadas, votos_jachajakisa, votos_patria, votos_blancos, votos_nulos, total_votos, papeletas_no_utilizadas)
    SELECT 
        1,
        (SELECT COUNT(*) FROM public.mesas WHERE activa = TRUE),
        COUNT(rm.id),
        COALESCE(SUM(rm.votos_jachajakisa), 0),
        COALESCE(SUM(rm.votos_patria), 0),
        COALESCE(SUM(rm.votos_blancos), 0),
        COALESCE(SUM(rm.votos_nulos), 0),
        COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria + rm.votos_blancos + rm.votos_nulos), 0),
        COALESCE(SUM(rm.papeletas_no_utilizadas), 0)
    FROM public.resultados_mesa rm
    WHERE rm.estado != 'observado';

    -- 2. Inicializar Municipios
    INSERT INTO public.stats_municipios (municipio_id, total_mesas, mesas_reportadas, votos_jachajakisa, votos_patria, votos_blancos, votos_nulos, total_votos, papeletas_no_utilizadas)
    SELECT 
        m.id,
        COUNT(DISTINCT ms.id),
        COUNT(DISTINCT rm.mesa_id),
        COALESCE(SUM(rm.votos_jachajakisa), 0),
        COALESCE(SUM(rm.votos_patria), 0),
        COALESCE(SUM(rm.votos_blancos), 0),
        COALESCE(SUM(rm.votos_nulos), 0),
        COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria + rm.votos_blancos + rm.votos_nulos), 0),
        COALESCE(SUM(rm.papeletas_no_utilizadas), 0)
    FROM public.municipios m
    LEFT JOIN public.zonas z ON z.municipio_id = m.id
    LEFT JOIN public.recintos r ON r.zona_id = z.id
    LEFT JOIN public.mesas ms ON ms.recinto_id = r.id
    LEFT JOIN public.resultados_mesa rm ON rm.mesa_id = ms.id AND rm.estado != 'observado'
    GROUP BY m.id;

    -- 3. Inicializar Recintos
    INSERT INTO public.stats_recintos (recinto_id, total_mesas, mesas_reportadas, votos_jachajakisa, votos_patria, votos_blancos, votos_nulos, total_votos, papeletas_no_utilizadas, tendencia)
    SELECT 
        r.id,
        COUNT(DISTINCT ms.id),
        COUNT(DISTINCT rm.mesa_id),
        COALESCE(SUM(rm.votos_jachajakisa), 0),
        COALESCE(SUM(rm.votos_patria), 0),
        COALESCE(SUM(rm.votos_blancos), 0),
        COALESCE(SUM(rm.votos_nulos), 0),
        COALESCE(SUM(rm.votos_jachajakisa + rm.votos_patria + rm.votos_blancos + rm.votos_nulos), 0),
        COALESCE(SUM(rm.papeletas_no_utilizadas), 0),
        CASE 
            WHEN SUM(COALESCE(rm.votos_jachajakisa,0)) > SUM(COALESCE(rm.votos_patria,0)) THEN 'JACHAJAKISA'
            WHEN SUM(COALESCE(rm.votos_patria,0)) > SUM(COALESCE(rm.votos_jachajakisa,0)) THEN 'PATRIA-ORURO'
            WHEN SUM(COALESCE(rm.votos_jachajakisa + rm.votos_patria + rm.votos_blancos + rm.votos_nulos, 0)) > 0 THEN 'EMPATE'
            ELSE 'SIN DATOS'
        END
    FROM public.recintos r
    LEFT JOIN public.mesas ms ON ms.recinto_id = r.id
    LEFT JOIN public.resultados_mesa rm ON rm.mesa_id = ms.id AND rm.estado != 'observado'
    GROUP BY r.id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Ejecutar recálculo inicial para poblar las tablas
SELECT public.recalculate_all_stats();

DO $$ BEGIN RAISE NOTICE '🚀 Arquitectura de Alto Rendimiento (Pro) desplegada con éxito.'; END $$;
