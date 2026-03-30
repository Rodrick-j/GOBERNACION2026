-- ============================================================
-- FIX: POLÍTICAS RLS PARA RECINTOS
-- Permite a superadmin y coordinadores actualizar coordenadas
-- ============================================================

-- 1. Eliminar política previa si existe (limpieza)
DROP POLICY IF EXISTS "admin_write_recintos" ON public.recintos;

-- 2. Crear política completa (ALL) para gestión de recintos
-- Esto permite INSERT, UPDATE, DELETE a los roles autorizados
CREATE POLICY "admin_all_recintos" ON public.recintos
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

-- Nota: La política SELECT ya existe como "auth_read_recintos"
