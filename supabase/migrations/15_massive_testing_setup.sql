-- ============================================================
-- GOBERNACION 2026 — MODO PRUEBA MASIVA (MASSIVE TESTING)
-- Este script habilita CIs de prueba y bypass de RLS.
-- ============================================================

-- 1. Política Temporal: Permitir inserción anónima (Solo para pruebas masivas)
-- ATENCIÓN: Eliminar antes de producción.
CREATE POLICY "testing_anon_results_insert" ON public.resultados_mesa 
FOR INSERT WITH CHECK (true);

-- 2. Función para poblar delegados de prueba
-- Asigna un CI único (comenzando en 10001) a CADA mesa de Oruro.
DO $$
DECLARE
    m_record RECORD;
    test_ci INT := 10000;
    mock_municipio_id INT;
BEGIN
    -- Obtener un municipio de referencia si no existe
    SELECT id INTO mock_municipio_id FROM public.municipios LIMIT 1;

    FOR m_record IN SELECT id, recinto_id FROM public.mesas WHERE activa = TRUE LOOP
        test_ci := test_ci + 1;
        
        -- Insertar delegado de prueba vinculado a la mesa
        INSERT INTO public.militantes (
            id, 
            nombre, 
            apellido_paterno, 
            ci, 
            mesa_id, 
            rol_electoral, 
            municipio_id,
            es_admin
        )
        VALUES (
            gen_random_uuid(),
            'TESTER',
            'MESA_' || test_ci,
            test_ci::TEXT,
            m_record.id,
            'titular',
            (SELECT zona_id FROM public.recintos WHERE id = m_record.recinto_id LIMIT 1), -- Fallback a zona si municipio_id no está directo
            FALSE
        ) 
        ON CONFLICT (ci) DO UPDATE SET mesa_id = m_record.id;
    END LOOP;
    
    RAISE NOTICE 'Se han habilitado % CIs de prueba (desde 10001)', (test_ci - 10000);
END $$;
