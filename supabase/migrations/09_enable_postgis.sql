-- ============================================================
-- GOBERNACION 2026 — HABILITAR POSTGIS Y CAPAS ESPACIALES
-- ============================================================

-- 1. Habilitar la extensión PostGIS
CREATE EXTENSION IF NOT EXISTS postgis;

-- 2. Agregar la columna geográfica (punto) a la tabla de recintos
-- Usamos el SRID 4326 (WGS 84), estándar para GPS/Leaflet
ALTER TABLE public.recintos 
ADD COLUMN IF NOT EXISTS location geography(POINT, 4326);

-- 3. Crear índice espacial GIST para búsquedas rápidas (proximidad, áreas)
CREATE INDEX IF NOT EXISTS idx_recintos_location 
ON public.recintos USING GIST (location);

-- 4. Función para sincronizar automáticamente 'location' desde 'lat' y 'lon'
CREATE OR REPLACE FUNCTION public.fn_sync_recinto_location()
RETURNS TRIGGER AS $$
BEGIN
    IF (NEW.lat IS NOT NULL AND NEW.lon IS NOT NULL) THEN
        -- ST_SetSRID(ST_MakePoint(lon, lat), 4326) crea el punto geométrico
        -- Luego se convierte a ::geography para cálculos de distancia real (metros)
        NEW.location := ST_SetSRID(ST_MakePoint(NEW.lon, NEW.lat), 4326)::geography;
    ELSE
        NEW.location := NULL;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 5. Trigger que dispara la sincronización antes de insertar o actualizar lat/lon
DROP TRIGGER IF EXISTS trigger_sync_recinto_location ON public.recintos;
CREATE TRIGGER trigger_sync_recinto_location
    BEFORE INSERT OR UPDATE OF lat, lon ON public.recintos
    FOR EACH ROW
    EXECUTE FUNCTION public.fn_sync_recinto_location();

-- 6. Migración inicial: poblar la columna 'location' para los registros existentes
UPDATE public.recintos
SET location = ST_SetSRID(ST_MakePoint(lon, lat), 4326)::geography
WHERE lat IS NOT NULL AND lon IS NOT NULL;

-- Notificación de éxito
DO $$ 
BEGIN 
    RAISE NOTICE '✅ PostGIS habilitado y columna location sincronizada en public.recintos';
END $$;
