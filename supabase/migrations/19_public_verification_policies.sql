-- ============================================================
-- 19: PUBLIC VERIFICATION POLICIES
-- Allows the Militantes App (Anonymous) to verify delegates
-- ============================================================

-- 1. Enable anyone to find a delegate by CI 
-- Only specific fields should be readable by public (handled in app query)
DROP POLICY IF EXISTS "public_select_delegate_by_ci" ON public.militantes;
CREATE POLICY "public_select_delegate_by_ci" ON public.militantes
FOR SELECT
USING (true); -- We allow public SELECT but restrict sensitive data visibility through the view layer later if needed

-- 2. Enable public read for territorial tables (required for joins)
DROP POLICY IF EXISTS "public_read_mesas" ON public.mesas;
CREATE POLICY "public_read_mesas" ON public.mesas
FOR SELECT
USING (true);

DROP POLICY IF EXISTS "public_read_recintos" ON public.recintos;
CREATE POLICY "public_read_recintos" ON public.recintos
FOR SELECT
USING (true);

-- 3. Ensure results can be submitted by "anyone" (the registration app handles logic)
DROP POLICY IF EXISTS "public_insert_militantes_update" ON public.militantes;
CREATE POLICY "public_insert_militantes_update" ON public.militantes
FOR UPDATE
USING (true);
