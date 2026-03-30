-- Añadir columna de relación con el recinto electoral
ALTER TABLE public.militantes 
ADD COLUMN IF NOT EXISTS recinto_id BIGINT REFERENCES public.recintos(id);

-- Índice para mejorar la velocidad de las consultas de asignación
CREATE INDEX IF NOT EXISTS idx_militantes_recinto ON public.militantes(recinto_id);
