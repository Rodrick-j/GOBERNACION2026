-- ============================================================
-- GOBERNACION 2026 — FINAL AUDIT & UNIFICATION
-- Correcciones finales de estructura y auditoría
-- ============================================================

-- 1. GEODATA EN MILITANTES
-- Agregamos la columna específica para guardar el JSON de geolocalización (biometría/registro)
ALTER TABLE public.militantes ADD COLUMN IF NOT EXISTS geodata_identidad JSONB;

-- Migración de datos: Mover JSON de cargo_interno a geodata_identidad
UPDATE public.militantes 
SET 
  geodata_identidad = cargo_interno::JSONB,
  cargo_interno = 'Militante' -- Valor por defecto limpio
WHERE 
  cargo_interno LIKE '{"%'; -- Solo si parece un JSON

-- 2. UNIFICACIÓN DE AUDITORÍA
-- Actualizamos la función de auditoría para que escriba en logs_auditoria
CREATE OR REPLACE FUNCTION public.fn_audit_resultados()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO public.logs_auditoria(usuario_id, accion, tabla, registro_id, detalles)
        VALUES(NEW.cargado_por, 'CREATE', 'resultados_mesa', NEW.id::TEXT, to_jsonb(NEW));
    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO public.logs_auditoria(usuario_id, accion, tabla, registro_id, detalles)
        VALUES(NEW.cargado_por, 'UPDATE', 'resultados_mesa', NEW.id::TEXT, 
               jsonb_build_object('antes', to_jsonb(OLD), 'despues', to_jsonb(NEW)));
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, auth, extensions;

-- 3. LIMPIEZA
-- Desactivar el trigger anterior que apuntaba a auditoria_log (si existe)
-- drop trigger if exists trigger_audit_resultados on public.resultados_mesa;
-- El trigger trigger_audit_resultados ya existe, se mantiene pero ahora usa la función actualizada que escribe en logs_auditoria.

-- Deshabilitar la tabla antigua para evitar inserciones accidentales
-- (No la borramos por si el usuario quiere respaldar datos)
ALTER TABLE IF EXISTS public.auditoria_log RENAME TO _auditoria_log_obsoleta;

-- 4. ÍNDICE PARA GEODATA
CREATE INDEX IF NOT EXISTS idx_militantes_geodata ON public.militantes USING GIN (geodata_identidad);

COMMENT ON COLUMN public.militantes.geodata_identidad IS 'Datos de geolocalización capturados durante el registro del militante (JSON).';
