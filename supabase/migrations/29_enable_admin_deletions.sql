-- ============================================================
-- GOBERNACION 2026 — HABILITACIÓN DE ELIMINACIÓN PARA ADMINS
-- Permite que Coordinadores puedan limpiar registros según su nivel
-- ============================================================

-- 1. MILITANTES (Delegados)
-- Permite borrar a Superadmin, Coord Dpto (todo) y Coord Muni (su municipio)
DROP POLICY IF EXISTS "militantes_delete_admin" ON public.militantes;
DROP POLICY IF EXISTS "militantes_delete_admin_v2" ON public.militantes;

CREATE POLICY "militantes_delete_admin_v2" ON public.militantes 
    FOR DELETE USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (
            public.get_user_rol() = 'coordinador_muni' 
            AND municipio_id = public.get_user_municipio()
        )
    );

-- 2. RESULTADOS_MESA (Actas y Votos)
-- Permite borrar a Superadmin, Coord Dpto (todo) y Coord Muni (su municipio)
DROP POLICY IF EXISTS "resultados_delete_admin" ON public.resultados_mesa;
DROP POLICY IF EXISTS "resultados_delete_admin_v2" ON public.resultados_mesa;

CREATE POLICY "resultados_delete_admin_v2" ON public.resultados_mesa 
    FOR DELETE USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (
            public.get_user_rol() = 'coordinador_muni' 
            AND EXISTS (
                SELECT 1 FROM public.mesas m
                JOIN public.recintos r ON r.id = m.recinto_id
                JOIN public.zonas z ON z.id = r.zona_id
                WHERE m.id = public.resultados_mesa.mesa_id 
                AND z.municipio_id = public.get_user_municipio()
            )
        )
    );

-- 3. USUARIOS (Perfiles)
-- Permite que el Coordinador Departamental gestione usuarios (útil para corregir accesos)
DROP POLICY IF EXISTS "usuarios_all_admin" ON public.usuarios;
DROP POLICY IF EXISTS "usuarios_all_admin_v2" ON public.usuarios;

CREATE POLICY "usuarios_all_admin_v2" ON public.usuarios 
    FOR ALL USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
    );

-- 4. DOCUMENTOS
DROP POLICY IF EXISTS "documentos_delete_admin" ON public.documentos;
DROP POLICY IF EXISTS "documentos_delete_admin_v2" ON public.documentos;

CREATE POLICY "documentos_delete_admin_v2" ON public.documentos 
    FOR DELETE USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (
            public.get_user_rol() = 'coordinador_muni' 
            AND militante_id IN (
                SELECT id FROM public.militantes 
                WHERE municipio_id = public.get_user_municipio()
            )
        )
    );

-- 5. ACTIVIDAD MILITANTE
DROP POLICY IF EXISTS "actividad_delete_admin" ON public.actividad_militante;
DROP POLICY IF EXISTS "actividad_delete_admin_v2" ON public.actividad_militante;

CREATE POLICY "actividad_delete_admin_v2" ON public.actividad_militante 
    FOR DELETE USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
    );

-- 6. REFUERZO DE INFRAESTRUCTURA (Recintos y Mesas)
-- Aseguramos que tengan ALL activo para coordinadores (esto ya estaba en la 24, pero reforzamos)
DROP POLICY IF EXISTS "admin_all_mesas_v3" ON public.mesas;
CREATE POLICY "admin_all_mesas_v3" ON public.mesas
    FOR ALL USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (
            public.get_user_rol() = 'coordinador_muni' 
            AND EXISTS (
                SELECT 1 FROM public.recintos r
                JOIN public.zonas z ON z.id = r.zona_id
                WHERE r.id = public.mesas.recinto_id 
                AND z.municipio_id = public.get_user_municipio()
            )
        )
    );

DROP POLICY IF EXISTS "admin_all_recintos_v3" ON public.recintos;
CREATE POLICY "admin_all_recintos_v3" ON public.recintos
    FOR ALL USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (
            public.get_user_rol() = 'coordinador_muni' 
            AND EXISTS (
                SELECT 1 FROM public.zonas z 
                WHERE z.id = public.recintos.zona_id 
                AND z.municipio_id = public.get_user_municipio()
            )
        )
    );

-- Log de éxito
DO $$ BEGIN RAISE NOTICE '✅ Permisos de eliminación habilitados para roles administrativos.'; END $$;
