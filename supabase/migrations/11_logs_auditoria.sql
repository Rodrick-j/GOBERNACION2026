-- ============================================================
-- GOBERNACION 2026 — AUDITORÍA DE SEGURIDAD
-- Registro de acciones críticas para trazabilidad
-- ============================================================

CREATE TABLE IF NOT EXISTS public.logs_auditoria (
    id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    usuario_id   UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    accion       TEXT NOT NULL,  -- 'CREATE', 'UPDATE', 'DELETE', 'LOGIN', etc.
    tabla        TEXT,           -- 'militantes', 'recintos', etc.
    registro_id  TEXT,           -- UUID o ID correlativo del registro afectado
    detalles     JSONB,          -- { "antes": {...}, "despues": {...} }
    ip_address   TEXT,
    user_agent   TEXT,
    created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- Habilitar RLS
ALTER TABLE public.logs_auditoria ENABLE ROW LEVEL SECURITY;

-- POLÍTICAS
-- 1. Los superadmins y auditores pueden ver todos los logs
CREATE POLICY "Superadmins y Auditores ven todo"
ON public.logs_auditoria FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.usuarios u
        JOIN public.roles r ON u.rol_id = r.id
        WHERE u.id = auth.uid()
        AND r.nombre IN ('superadmin', 'auditor')
    )
);

-- 2. Cualquier usuario autenticado puede INSERTAR un log (cuando realiza una acción)
CREATE POLICY "Autenticados pueden insertar logs"
ON public.logs_auditoria FOR INSERT
TO authenticated
WITH CHECK (auth.uid() = usuario_id);

-- Índices para búsqueda rápida
CREATE INDEX IF NOT EXISTS idx_logs_usuario ON public.logs_auditoria(usuario_id);
CREATE INDEX IF NOT EXISTS idx_logs_tabla   ON public.logs_auditoria(tabla);
CREATE INDEX IF NOT EXISTS idx_logs_fecha   ON public.logs_auditoria(created_at DESC);

COMMENT ON TABLE public.logs_auditoria IS 'Historial detallado de cambios críticos para seguridad y rendición de cuentas.';
