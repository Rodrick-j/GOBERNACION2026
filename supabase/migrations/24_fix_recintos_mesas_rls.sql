-- ============================================================
-- GOBERNACION 2026 — FIJACIÓN DE PERMISOS PARA RECINTOS Y MESAS
-- Permite que Coordinadores gestionen la estructura electoral
-- ============================================================

-- 1. Corregir permisos en la tabla de MESAS
-- Eliminamos las políticas anteriores para recrearlas con permisos ampliados.
DROP POLICY IF EXISTS "admin_write_mesas" ON public.mesas;
DROP POLICY IF EXISTS "admin_all_mesas_v2" ON public.mesas;

-- Nueva política que permite a Superadmin, Coordinadores Dpto y Coordinadores Muni (dentro de su municipio)
-- Esto es crucial porque el Dashboard intenta insertar mesas al crear un recinto.
CREATE POLICY "admin_all_mesas_v2" ON public.mesas
    FOR ALL 
    USING (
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
    )
    WITH CHECK (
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

-- 2. Asegurar que los RECINTOS también tengan la política completa para coordinadores
-- (Refuerza lo establecido en la migración 08 para evitar inconsistencias)
DROP POLICY IF EXISTS "admin_all_recintos" ON public.recintos;
DROP POLICY IF EXISTS "admin_all_recintos_v2" ON public.recintos;

CREATE POLICY "admin_all_recintos_v2" ON public.recintos
    FOR ALL 
    USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (
            public.get_user_rol() = 'coordinador_muni' 
            AND EXISTS (
                SELECT 1 FROM public.zonas z 
                WHERE z.id = public.recintos.zona_id 
                AND z.municipio_id = public.get_user_municipio()
            )
        )
    )
    WITH CHECK (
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

-- Registro de éxito en consola
DO $$ BEGIN RAISE NOTICE '✅ Permisos de estructura (Recintos/Mesas) actualizados con éxito.'; END $$;
