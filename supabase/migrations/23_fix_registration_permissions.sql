-- ============================================================
-- GOBERNACION 2026 — CORRECCIÓN DE PERMISOS DE REGISTRO
-- Permite que Coordinadores y Capturistas gestionen personal
-- ============================================================

-- 1. Ampliar permisos en la función de promoción de militantes
-- Ahora permite que Coordinadores Departamentales también puedan habilitar accesos.
CREATE OR REPLACE FUNCTION public.crear_usuario_desde_militante(m_id UUID)
RETURNS TEXT AS $$
DECLARE
    m_record RECORD;
    new_user_id UUID;
    caller_role_id INT;
    superadmin_role_id INT;
    coord_dpto_role_id INT;
    hashed_pass TEXT;
    target_email TEXT;
BEGIN
    -- A. Obtener IDs de roles para validación
    SELECT id INTO superadmin_role_id FROM public.roles WHERE nombre = 'superadmin';
    SELECT id INTO coord_dpto_role_id FROM public.roles WHERE nombre = 'coordinador_dpto';

    -- B. Validar quién llama (Superadmin o Coordinador Departamental)
    SELECT rol_id INTO caller_role_id FROM public.usuarios WHERE id = auth.uid();
    
    IF NOT FOUND OR (caller_role_id != superadmin_role_id AND caller_role_id != coord_dpto_role_id) THEN
        RAISE EXCEPTION 'Privilegios insuficientes. Solo el Superadmin o Coordinadores Departamentales pueden habilitar accesos.';
    END IF;

    -- C. Obtener datos del militante
    SELECT nombre, apellido_paterno, ci, telefono INTO m_record 
    FROM public.militantes WHERE id = m_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Militante no encontrado.';
    END IF;

    IF m_record.telefono IS NULL OR LENGTH(m_record.telefono) < 8 THEN
        RAISE EXCEPTION 'El militante debe tener un número de teléfono de al menos 8 dígitos para habilitar su acceso.';
    END IF;

    -- D. Preparar el email (formato login)
    target_email := m_record.telefono || '@jacha.bo';

    -- E. Verificar si el usuario ya existe en Supabase Auth
    SELECT id INTO new_user_id FROM auth.users WHERE email = target_email;

    IF new_user_id IS NOT NULL THEN
        -- Si ya existe en Auth, verificar si tiene perfil en public.usuarios
        IF EXISTS (SELECT 1 FROM public.usuarios WHERE id = new_user_id) THEN
            RETURN 'El usuario ya tiene acceso habilitado y perfil creado.';
        ELSE
            -- Crear el perfil vinculado
            INSERT INTO public.usuarios (id, nombre, apellido, ci, telefono, email, rol_id, activo)
            VALUES (
                new_user_id, 
                m_record.nombre, 
                m_record.apellido_paterno, 
                m_record.ci, 
                m_record.telefono, 
                target_email, 
                (SELECT id FROM public.roles WHERE nombre = 'capturista'),
                TRUE
            );
            RETURN 'Perfil público vinculado a cuenta de acceso existente.';
        END IF;
    END IF;

    -- F. Crear el usuario en auth.users
    -- Password por defecto: jacha2026
    hashed_pass := crypt('jacha2026', gen_salt('bf', 10));
    new_user_id := uuid_generate_v4();

    INSERT INTO auth.users (
        instance_id, id, aud, role, email, encrypted_password, 
        email_confirmed_at, recovery_sent_at, last_sign_in_at, 
        raw_app_meta_data, raw_user_meta_data, created_at, updated_at, 
        confirmation_token, email_change, email_change_token_new, recovery_token,
        is_super_admin, phone
    ) VALUES (
        '00000000-0000-0000-0000-000000000000', new_user_id, 'authenticated', 'authenticated', 
        target_email, hashed_pass, NOW(), NOW(), NOW(),
        '{"provider":"email","providers":["email"]}', 
        jsonb_build_object('role', 'admin', 'nombre', m_record.nombre, 'paterno', m_record.apellido_paterno), 
        NOW(), NOW(),
        '', '', '', '',
        FALSE, m_record.telefono
    );

    -- G. Vincularlo en public.usuarios
    INSERT INTO public.usuarios (id, nombre, apellido, ci, telefono, email, rol_id, activo)
    VALUES (
        new_user_id, 
        m_record.nombre, 
        m_record.apellido_paterno, 
        m_record.ci, 
        m_record.telefono, 
        target_email, 
        (SELECT id FROM public.roles WHERE nombre = 'capturista'), 
        TRUE
    );

    -- H. Marcar militante como con acceso habilitado
    UPDATE public.militantes SET es_admin = TRUE WHERE id = m_id;

    RETURN 'Acceso habilitado con éxito. Usuario: ' || target_email;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;

-- 2. Actualizar RLS para Militantes (Permitir gestión de Delegados a Capturistas)
-- Eliminamos las políticas anteriores para recrearlas con permisos ampliados.
DROP POLICY IF EXISTS "militantes_update" ON public.militantes;
DROP POLICY IF EXISTS "militantes_update_v2" ON public.militantes;

CREATE POLICY "militantes_update_v2" ON public.militantes 
    FOR UPDATE
    USING (
        public.get_user_rol() IN ('superadmin', 'coordinador_dpto')
        OR (public.get_user_rol() IN ('coordinador_muni', 'capturista') 
            AND municipio_id = public.get_user_municipio())
    );

-- 3. Asegurar que los Coordinadores Departamentales puedan gestionar los usuarios creados
DROP POLICY IF EXISTS "usuarios_insert" ON public.usuarios;
DROP POLICY IF EXISTS "usuarios_insert_v2" ON public.usuarios;

CREATE POLICY "usuarios_insert_v2" ON public.usuarios 
    FOR INSERT
    WITH CHECK (public.get_user_rol() IN ('superadmin', 'coordinador_dpto'));

-- Log de éxito
DO $$ BEGIN RAISE NOTICE '✅ Permisos de registro corregidos para Admin y Delegados.'; END $$;
