-- ============================================================
-- 32: FIX REALTIME AND STATS BUG (SUMATORIA + CONEXIÓN)
-- Corrige el error de sumas nulas y activa el flujo en vivo
-- ============================================================

-- 1. Redefinir la función del trigger con COALESCE para evitar sumas NULL
CREATE OR REPLACE FUNCTION public.fn_refresh_stats_on_result()
RETURNS TRIGGER AS $$
DECLARE
    curr_recinto_id INT;
    curr_municipio_id INT;
    v_diff_jach INT; v_diff_patria INT; v_diff_blancos INT; v_diff_nulos INT; v_diff_papeletas INT;
    v_diff_reportada INT := 0;
BEGIN
    -- 1. Identificar Recinto y Municipio
    SELECT r.id, z.municipio_id INTO curr_recinto_id, curr_municipio_id
    FROM public.mesas m
    JOIN public.recintos r ON r.id = m.recinto_id
    JOIN public.zonas z ON z.id = r.zona_id
    WHERE m.id = COALESCE(NEW.mesa_id, OLD.mesa_id);

    -- 2. Calcular Diferencias con COALESCE para evitar propagación de NULL
    IF (TG_OP = 'INSERT') THEN
        v_diff_jach := COALESCE(NEW.votos_jachajakisa, 0);
        v_diff_patria := COALESCE(NEW.votos_patria, 0);
        v_diff_blancos := COALESCE(NEW.votos_blancos, 0);
        v_diff_nulos := COALESCE(NEW.votos_nulos, 0);
        v_diff_papeletas := COALESCE(NEW.papeletas_no_utilizadas, 0);
        v_diff_reportada := 1;
    ELSIF (TG_OP = 'UPDATE') THEN
        v_diff_jach := COALESCE(NEW.votos_jachajakisa, 0) - COALESCE(OLD.votos_jachajakisa, 0);
        v_diff_patria := COALESCE(NEW.votos_patria, 0) - COALESCE(OLD.votos_patria, 0);
        v_diff_blancos := COALESCE(NEW.votos_blancos, 0) - COALESCE(OLD.votos_blancos, 0);
        v_diff_nulos := COALESCE(NEW.votos_nulos, 0) - COALESCE(OLD.votos_nulos, 0);
        v_diff_papeletas := COALESCE(NEW.papeletas_no_utilizadas, 0) - COALESCE(OLD.papeletas_no_utilizadas, 0);
        
        -- Si ya estaba reportado, la diferencia es 0. Si no, es 1. (Simplificado)
        v_diff_reportada := 0; 
    ELSIF (TG_OP = 'DELETE') THEN
        v_diff_jach := -COALESCE(OLD.votos_jachajakisa, 0);
        v_diff_patria := -COALESCE(OLD.votos_patria, 0);
        v_diff_blancos := -COALESCE(OLD.votos_blancos, 0);
        v_diff_nulos := -COALESCE(OLD.votos_nulos, 0);
        v_diff_papeletas := -COALESCE(OLD.papeletas_no_utilizadas, 0);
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
    VALUES (
        curr_municipio_id, 
        v_diff_jach, 
        v_diff_patria, 
        v_diff_blancos, 
        v_diff_nulos, 
        (v_diff_jach + v_diff_patria + v_diff_blancos + v_diff_nulos), 
        v_diff_papeletas, 
        v_diff_reportada, 
        NOW()
    )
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
    VALUES (
        curr_recinto_id, 
        v_diff_jach, 
        v_diff_patria, 
        v_diff_blancos, 
        v_diff_nulos, 
        (v_diff_jach + v_diff_patria + v_diff_blancos + v_diff_nulos), 
        v_diff_papeletas, 
        v_diff_reportada, 
        NOW()
    )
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

-- 2. Habilitar Realtime para tablas de estadísticas
DO $$ 
BEGIN
    -- Asegurar que las tablas tengan REPLICA IDENTITY FULL para realtime confiable
    ALTER TABLE public.stats_global REPLICA IDENTITY FULL;
    ALTER TABLE public.stats_municipios REPLICA IDENTITY FULL;
    ALTER TABLE public.stats_recintos REPLICA IDENTITY FULL;

    -- Agregar tablas a la publicación de realtime
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'stats_global') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.stats_global;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'stats_municipios') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.stats_municipios;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables WHERE pubname = 'supabase_realtime' AND tablename = 'stats_recintos') THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.stats_recintos;
    END IF;
END $$;

-- 3. Ejecutar recálculo total para reparar datos corruptos por el bug anterior
SELECT public.recalculate_all_stats();

DO $$ BEGIN RAISE NOTICE '✅ Corrección de Realtime y Estadísticas aplicada y datos recalculados.'; END $$;
