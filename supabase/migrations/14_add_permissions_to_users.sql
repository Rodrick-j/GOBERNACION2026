-- ============================================================
-- GOBERNACION 2026 — PERMISOS GRANULARES PARA ADMINISTRADORES
-- ============================================================

-- 1. Agregar la columna a la tabla de usuarios
ALTER TABLE public.usuarios 
ADD COLUMN IF NOT EXISTS permisos JSONB DEFAULT NULL;

-- 2. Comentario descriptivo
COMMENT ON COLUMN public.usuarios.permisos IS 'Objeto JSON que almacena los permisos de acceso a las distintas secciones del dashboard.';

-- 3. Ejemplo de estructura: {"dashboard": true, "mapa": false}
-- Los usuarios existentes tendrán NULL por defecto, lo que traduce a acceso total.
