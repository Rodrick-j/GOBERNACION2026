-- ============================================================
-- GOBERNACION 2026 - FIX STORAGE UPLOAD POLICIES
-- ============================================================

-- 1. Asegurar que las politicas publicas de la base de datos esten libres
-- La restriccion de update real está controlada por la aplicación.
DROP POLICY IF EXISTS "public_update_resultados" ON public.resultados_mesa;
CREATE POLICY "public_update_resultados" ON public.resultados_mesa
FOR UPDATE TO public
USING (true)
WITH CHECK (true);

DROP POLICY IF EXISTS "public_insert_resultados" ON public.resultados_mesa;
CREATE POLICY "public_insert_resultados" ON public.resultados_mesa
FOR INSERT TO public
WITH CHECK (true);

-- 2. Asegurar politicas del BUCKET (Storage)
-- Si las imagenes dan error "violates row-level security policy", suele ser porque
-- el bucket de Storage (gobernacion-docs) restringe carpetas o bloquea el INSERT/UPDATE.

-- Crear policy para INSERT (subir archivos nuevos)
DROP POLICY IF EXISTS "public_storage_insert" ON storage.objects;
CREATE POLICY "public_storage_insert" 
ON storage.objects FOR INSERT TO public
WITH CHECK ( bucket_id = 'gobernacion-docs' );

-- Crear policy para UPDATE (sobreescribir archivos/upsert)
DROP POLICY IF EXISTS "public_storage_update" ON storage.objects;
CREATE POLICY "public_storage_update" 
ON storage.objects FOR UPDATE TO public
USING ( bucket_id = 'gobernacion-docs' )
WITH CHECK ( bucket_id = 'gobernacion-docs' );

-- Crear policy para SELECT (leer url de las fotos)
DROP POLICY IF EXISTS "public_storage_select" ON storage.objects;
CREATE POLICY "public_storage_select" 
ON storage.objects FOR SELECT TO public
USING ( bucket_id = 'gobernacion-docs' );
