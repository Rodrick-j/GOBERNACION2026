-- ============================================================
-- GOBERNACION 2026 — ROW LEVEL SECURITY (RLS)
-- Seguridad granular por rol y jurisdicción
-- ============================================================

-- Helper function: obtener rol del usuario actual
CREATE OR REPLACE FUNCTION public.get_user_rol()
RETURNS TEXT AS $$
    SELECT r.nombre
    FROM public.usuarios u
    JOIN public.roles r ON r.id = u.rol_id
    WHERE u.id = auth.uid()
    LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER STABLE;

-- Helper function: obtener municipio del usuario actual
CREATE OR REPLACE FUNCTION public.get_user_municipio()
RETURNS INT AS $$
    SELECT municipio_id FROM public.usuarios WHERE id = auth.uid() LIMIT 1;
$$ LANGUAGE SQL SECURITY DEFINER STABLE;

-- ============================================================
-- HABILITAR RLS EN TODAS LAS TABLAS
-- ============================================================
ALTER TABLE public.usuarios           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.militantes         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resultados_mesa    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.actividad_militante ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.documentos         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.auditoria_log      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mesas              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.recintos           ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.zonas              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.municipios         ENABLE ROW LEVEL SECURITY;

-- Tablas de referencia: lectura libre para usuarios autenticados
ALTER TABLE public.departamentos      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.provincias         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.roles              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.elecciones         ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- POLÍTICAS — TABLAS DE REFERENCIA (lectura libre autenticado)
-- ============================================================
CREATE POLICY "auth_read_departamentos" ON public.departamentos
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_provincias" ON public.provincias
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_municipios" ON public.municipios
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_zonas" ON public.zonas
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_recintos" ON public.recintos
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_mesas" ON public.mesas
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_roles" ON public.roles
    FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "auth_read_elecciones" ON public.elecciones
    FOR SELECT USING (auth.role() = 'authenticated');

-- Solo superadmin puede modificar tablas de referencia
CREATE POLICY "admin_write_mesas" ON public.mesas
    FOR ALL USING (public.get_user_rol() = 'superadmin');

-- ============================================================
-- POLÍTICAS — USUARIOS
-- ============================================================
-- Ver: cada usuario ve su propio perfil; admin/coord ven su jurisdicción
CREATE POLICY "usuarios_select" ON public.usuarios FOR SELECT
    USING (
        id = auth.uid()
        OR public.get_user_rol() IN ('superadmin', 'auditor', 'coordinador_dpto')
        OR (public.get_user_rol() = 'coordinador_muni'
            AND municipio_id = public.get_user_municipio())
    );

-- Crear/modificar usuarios: solo superadmin y coordinadores
CREATE POLICY "usuarios_insert" ON public.usuarios FOR INSERT
    WITH CHECK (public.get_user_rol() IN ('superadmin', 'coordinador_dpto'));

CREATE POLICY "usuarios_all_admin" ON public.usuarios FOR ALL
    USING (public.get_user_rol() = 'superadmin');

-- ============================================================
-- POLÍTICAS — MILITANTES
-- ============================================================
-- Ver militantes según jurisdicción del usuario
CREATE POLICY "militantes_select" ON public.militantes FOR SELECT
    USING (
        public.get_user_rol() IN ('superadmin', 'auditor', 'coordinador_dpto')
        OR (public.get_user_rol() IN ('coordinador_muni', 'capturista')
            AND municipio_id = public.get_user_municipio())
        OR (public.get_user_rol() = 'militante'
            AND registrado_por = auth.uid())
    );

-- Registrar militantes: capturistas y coordinadores
CREATE POLICY "militantes_insert" ON public.militantes FOR INSERT
    WITH CHECK (
        public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
    );

-- Editar militantes: solo coordinadores y superadmin
CREATE POLICY "militantes_update" ON public.militantes FOR UPDATE
    USING (
        public.get_user_rol() IN ('superadmin','coordinador_dpto')
        OR (public.get_user_rol() = 'coordinador_muni'
            AND municipio_id = public.get_user_municipio())
    );

CREATE POLICY "militantes_delete_admin" ON public.militantes FOR DELETE
    USING (public.get_user_rol() = 'superadmin');

-- ============================================================
-- POLÍTICAS — RESULTADOS ELECTORALES
-- ============================================================
-- Ver resultados: todos los autenticados pueden ver
CREATE POLICY "resultados_select" ON public.resultados_mesa FOR SELECT
    USING (auth.role() = 'authenticated');

-- Cargar resultados: capturistas y coordinadores
CREATE POLICY "resultados_insert" ON public.resultados_mesa FOR INSERT
    WITH CHECK (
        public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
    );

-- Modificar: solo coordinadores y superadmin
CREATE POLICY "resultados_update" ON public.resultados_mesa FOR UPDATE
    USING (
        public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni')
    );

CREATE POLICY "resultados_delete_admin" ON public.resultados_mesa FOR DELETE
    USING (public.get_user_rol() = 'superadmin');

-- ============================================================
-- POLÍTICAS — AUDIT LOG (solo lectura para auditores y admin)
-- ============================================================
CREATE POLICY "auditoria_select" ON public.auditoria_log FOR SELECT
    USING (public.get_user_rol() IN ('superadmin', 'auditor'));

-- Audit log solo se escribe via triggers, nunca directamente
CREATE POLICY "auditoria_insert_trigger" ON public.auditoria_log FOR INSERT
    WITH CHECK (public.get_user_rol() = 'superadmin');

-- ============================================================
-- POLÍTICAS — DOCUMENTOS
-- ============================================================
CREATE POLICY "documentos_select" ON public.documentos FOR SELECT
    USING (
        public.get_user_rol() IN ('superadmin', 'auditor', 'coordinador_dpto')
        OR (public.get_user_rol() IN ('coordinador_muni', 'capturista')
            AND militante_id IN (
                SELECT id FROM public.militantes
                WHERE municipio_id = public.get_user_municipio()
            ))
    );

CREATE POLICY "documentos_insert" ON public.documentos FOR INSERT
    WITH CHECK (
        public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
    );

CREATE POLICY "documentos_delete_admin" ON public.documentos FOR DELETE
    USING (public.get_user_rol() = 'superadmin');

-- ============================================================
-- POLÍTICAS — ACTIVIDAD MILITANTE
-- ============================================================
CREATE POLICY "actividad_select" ON public.actividad_militante FOR SELECT
    USING (auth.role() = 'authenticated');

CREATE POLICY "actividad_insert" ON public.actividad_militante FOR INSERT
    WITH CHECK (
        public.get_user_rol() IN ('superadmin','coordinador_dpto','coordinador_muni','capturista')
    );

CREATE POLICY "actividad_delete_admin" ON public.actividad_militante FOR DELETE
    USING (public.get_user_rol() = 'superadmin');
