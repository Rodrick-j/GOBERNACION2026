-- ============================================================
-- GOBERNACION 2026 — ACCESO ADMINISTRATIVO PARA MILITANTES
-- Solo permite que el Superadmin asigne acceso a otros
-- ============================================================

-- 1. Agregar la columna a la tabla de militantes
ALTER TABLE public.militantes ADD COLUMN IF NOT EXISTS es_admin BOOLEAN DEFAULT FALSE;

-- 2. Función para crear el usuario de acceso (Solo ejecutable por Superadmin)
CREATE OR REPLACE FUNCTION public.crear_usuario_desde_militante(m_id UUID)
RETURNS TEXT AS $$
DECLARE
    m_record RECORD;
    new_user_id UUID;
    superadmin_role_id INT;
    caller_role_id INT;
    hashed_pass TEXT;
    target_email TEXT;
BEGIN
    -- A. Obtener el ID del rol superadmin
    SELECT id INTO superadmin_role_id FROM public.roles WHERE nombre = 'superadmin';

    -- B. Validar que el que llama sea un Superadmin (Seguridad Capa 2)
    SELECT rol_id INTO caller_role_id FROM public.usuarios WHERE id = auth.uid();
    
    IF NOT FOUND OR caller_role_id != superadmin_role_id THEN
        RAISE EXCEPTION 'Solo el Superadmin principal puede asignar accesos administrativos.';
    END IF;

    -- C. Obtener datos del militante
    SELECT nombre, apellido_paterno, ci, telefono INTO m_record 
    FROM public.militantes WHERE id = m_id;
    
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Militante no encontrado.';
    END IF;

    IF m_record.telefono IS NULL OR LENGTH(m_record.telefono) < 8 THEN
        RAISE EXCEPTION 'El militante debe tener un número de teléfono de 8 dígitos para acceder.';
    END IF;

    -- D. Preparar el email ficticio (formato: xxxxxxxx@jacha.bo)
    target_email := m_record.telefono || '@jacha.bo';

    -- E. Verificar si el usuario ya existe en auth.users
    SELECT id INTO new_user_id FROM auth.users WHERE email = target_email;

    IF new_user_id IS NOT NULL THEN
        -- Si ya existe en auth.users, verificamos si existe en public.usuarios
        IF EXISTS (SELECT 1 FROM public.usuarios WHERE id = new_user_id) THEN
            RETURN 'El usuario ya tiene acceso habilitado y perfil creado.';
        ELSE
            -- Si existe en auth pero no en public, creamos el perfil público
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

    RETURN 'Acceso administrativo habilitado con éxito. Usuario: ' || target_email;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;