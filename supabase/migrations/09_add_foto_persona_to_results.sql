-- Add foto_persona_url to resultados_mesa for 19th April priority flow
ALTER TABLE public.resultados_mesa ADD COLUMN IF NOT EXISTS foto_persona_url TEXT;
