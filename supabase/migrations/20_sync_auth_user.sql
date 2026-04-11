-- ============================================================
-- SINCRONIZACIÓN DE CREDENCIALES (AUTH.USERS <-> PUBLIC.USUARIOS)
-- Permite al Superadmin actualizar el login de un administrador
-- cuando cambia su número de teléfono.
-- ============================================================

CREATE OR REPLACE FUNCTION public.sincronizar_auth_usuario(u_id UUID, nuevo_telefono TEXT)
RETURNS TEXT AS $$
DECLARE
    superadmin_role_id INT;
    caller_role_id INT;
    nuevo_email TEXT;
BEGIN
    -- 1. Obtener el ID del rol superadmin
    SELECT id INTO superadmin_role_id FROM public.roles WHERE nombre = 'superadmin';

    -- 2. Validar que el que llama sea un Superadmin
    SELECT rol_id INTO caller_role_id FROM public.usuarios WHERE id = auth.uid();
    
    IF NOT FOUND OR caller_role_id != superadmin_role_id THEN
        RAISE EXCEPTION 'Solo el Superadmin puede sincronizar credenciales de autenticación.';
    END IF;

    -- 3. Preparar el nuevo email/usuario
    nuevo_email := nuevo_telefono || '@jacha.bo';

    -- 4. Actualizar la tabla de autenticación de Supabase (auth.users)
    -- Nota: Al ser SECURITY DEFINER, esta función tiene permisos para tocar auth.users
    UPDATE auth.users 
    SET 
        email = nuevo_email,
        phone = nuevo_telefono,
        updated_at = NOW(),
        raw_user_meta_data = raw_user_meta_data || jsonb_build_object('phone', nuevo_telefono)
    WHERE id = u_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'No se encontró la cuenta de autenticación para el usuario %', u_id;
    END IF;

    -- 5. Actualizar también el perfil público por seguridad
    UPDATE public.usuarios 
    SET 
        telefono = nuevo_telefono,
        email = nuevo_email 
    WHERE id = u_id;

    RETURN 'Sincronización exitosa. El nuevo usuario de acceso es: ' || nuevo_email;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;
