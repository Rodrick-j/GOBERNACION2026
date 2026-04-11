-- ============================================================
-- GOBERNACION 2026 — MIGRACIÓN 27
-- Hacer opcional el campo zona_id en recintos
-- ============================================================

ALTER TABLE public.recintos ALTER COLUMN zona_id DROP NOT NULL;
