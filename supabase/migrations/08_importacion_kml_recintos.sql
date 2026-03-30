-- Script Automático de Ingestión Masiva: RECINTOS ELECTORALES 2025
-- Generado por Inteligencia Artificial

-- 0. Agregar nuevas columnas a la tabla recintos si no existen
ALTER TABLE public.recintos ADD COLUMN IF NOT EXISTS distrito TEXT;
ALTER TABLE public.recintos ADD COLUMN IF NOT EXISTS circunscripcion TEXT;

-- 0.1 LIMPIEZA PREVIA: Garantizar que solo existan los recintos del KML
-- Desconectamos a los militantes de los recintos para evitar borrar a tus delegados por error
UPDATE public.militantes SET recinto_id = NULL;
-- Eliminamos los 453 recintos y mesas actuales de la base de datos
DELETE FROM public.recintos;
-- Reiniciamos los contadores para que empiecen limpios desde el 1 al 400
ALTER SEQUENCE IF EXISTS public.recintos_id_seq RESTART WITH 1;
ALTER SEQUENCE IF EXISTS public.mesas_id_seq RESTART WITH 1;


DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Liceo Antofagasta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Liceo Antofagasta', 'Calles: Vasquez Esq. Jorge Oblitas', v_zona_id, -17.959105, -67.111142, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Vasquez Esq. Jorge Oblitas', lat = -17.959105, lon = -67.111142, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Colegio Jesus Maria Fe y Alegria' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Colegio Jesus Maria Fe y Alegria', 'Av. Pagador, Villarroel y Jorge Oblitas', v_zona_id, -17.959653, -67.108069, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Pagador, Villarroel y Jorge Oblitas', lat = -17.959653, lon = -67.108069, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 6)
        FOR i IN 1..6 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Aniceto Arce' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Aniceto Arce', 'Av. 6 de Octubre, Sgto. Flores y Eusebio Lira', v_zona_id, -17.957485, -67.109614, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. 6 de Octubre, Sgto. Flores y Eusebio Lira', lat = -17.957485, lon = -67.109614, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Mcal. Andres De Santa Cruz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Mcal. Andres De Santa Cruz', 'Calles: Soria Galvarro, Eusebio Lira y Jorge Oblitas', v_zona_id, -17.958169, -67.114286, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Soria Galvarro, Eusebio Lira y Jorge Oblitas', lat = -17.958169, lon = -67.114286, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Estacion Central' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Estacion Central', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Jose Maria Sierra Galvarro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Jose Maria Sierra Galvarro', 'Av. Brasil Esq. San Felipe', v_zona_id, -17.975992, -67.107555, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Brasil Esq. San Felipe', lat = -17.975992, lon = -67.107555, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Mixto San Jose' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Mixto San Jose', 'Av. 6 de Agosto, Caro y Montesinos', v_zona_id, -17.967104, -67.106913, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. 6 de Agosto, Caro y Montesinos', lat = -17.967104, lon = -67.106913, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '10 de Febrero' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('10 de Febrero', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Antonio Jose De Sainz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Antonio Jose De Sainz', 'Av. Pagador, Sta. Barbara y Arce', v_zona_id, -17.976803, -67.112453, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Pagador, Sta. Barbara y Arce', lat = -17.976803, lon = -67.112453, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '10 de Febrero' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('10 de Febrero', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Particular Reekie' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Particular Reekie', 'Calles: Soria Galvarro Esquina Aldana', v_zona_id, -17.973439, -67.114474, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Soria Galvarro Esquina Aldana', lat = -17.973439, lon = -67.114474, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '10 de Febrero' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('10 de Febrero', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Simon Bolivar', 'Calles:  Murguia, La Plata y Pdte. Montes', v_zona_id, -17.97195, -67.115518, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  Murguia, La Plata y Pdte. Montes', lat = -17.97195, lon = -67.115518, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '10 de Febrero' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('10 de Febrero', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Ignacio Leon' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Ignacio Leon', 'Calles: Junin, Pagador y Potosi', v_zona_id, -17.969574, -67.110658, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Junin, Pagador y Potosi', lat = -17.969574, lon = -67.110658, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '10 de Febrero' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('10 de Febrero', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Donato Vasquez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Donato Vasquez', 'Calles: Soria Galvarro,  Ayacucho y Cochabamba', v_zona_id, -17.967839, -67.112721, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Soria Galvarro,  Ayacucho y Cochabamba', lat = -17.967839, lon = -67.112721, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Socavon' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Socavon', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Mcal. Antonio Jose De Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Mcal. Antonio Jose De Sucre', 'Calles: Junin Esq.George Washington', v_zona_id, -17.96788, -67.11536, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Junin Esq.George Washington', lat = -17.96788, lon = -67.11536, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Socavon' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Socavon', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Jorge Oblitas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Jorge Oblitas', 'Calles: Washington, Murguia y Sucre', v_zona_id, -17.970968, -67.116784, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Washington, Murguia y Sucre', lat = -17.970968, lon = -67.116784, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Socavon' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Socavon', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Particular Anglo Americano' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Particular Anglo Americano', 'Calles:  Mariano Baptista, Sucre y Bolivar', v_zona_id, -17.969357, -67.120074, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  Mariano Baptista, Sucre y Bolivar', lat = -17.969357, lon = -67.120074, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Luis Llosa   España' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Luis Llosa   España', 'Av. Villarroel Esq. Av. 6 de Octubre', v_zona_id, -17.960223, -67.109497, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Villarroel Esq. Av. 6 de Octubre', lat = -17.960223, lon = -67.109497, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Fac. De Derecho' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Fac. De Derecho', 'Av. 6 de Agosto Herrera y 1º de Noviembre', v_zona_id, -17.964905, -67.107368, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. 6 de Agosto Herrera y 1º de Noviembre', lat = -17.964905, lon = -67.107368, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Juan Misael Saracho' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Juan Misael Saracho', 'Av. Pagador, Montesinos y Herrera', v_zona_id, -17.965856, -67.109602, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Pagador, Montesinos y Herrera', lat = -17.965856, lon = -67.109602, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Eduardo Avaroa', 'Calles:  Potosi, Rodrigues y Aroma', v_zona_id, -17.96172, -67.10896, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  Potosi, Rodrigues y Aroma', lat = -17.96172, lon = -67.10896, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Socavon' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Socavon', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Particular Bolivia Japon' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Particular Bolivia Japon', 'Calles:  Camacho, Ayacucho y Cochabamba', v_zona_id, -17.96645, -67.115964, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  Camacho, Ayacucho y Cochabamba', lat = -17.96645, lon = -67.115964, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Alto Oruro' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Alto Oruro', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Alto Oruro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Alto Oruro', 'Calles: 30, 600  y 800', v_zona_id, -17.977714, -67.119679, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: 30, 600  y 800', lat = -17.977714, lon = -67.119679, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Particular Arrieta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Particular Arrieta', 'Av. 6 de Octubre 1º de Noviembre y León', v_zona_id, -17.963413, -67.110932, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. 6 de Octubre 1º de Noviembre y León', lat = -17.963413, lon = -67.110932, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Virgen Del Mar III' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Virgen Del Mar III', 'Av. Rajka Vackovic, Aroma y Rodriguez', v_zona_id, -17.962962, -67.105439, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Rajka Vackovic, Aroma y Rodriguez', lat = -17.962962, lon = -67.105439, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Estacion Central' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Estacion Central', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E.  Ildefonso Murguia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E.  Ildefonso Murguia', 'Calle: Bakovik entre Arce y San Felipe. Zona Central', v_zona_id, -17.975782, -67.10938, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle: Bakovik entre Arce y San Felipe. Zona Central', lat = -17.975782, lon = -67.10938, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Socavon' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Socavon', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Nuestra Señora del Socavón 1' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Nuestra Señora del Socavón 1', 'Calle Bautista entre Adolfo Mier/ Zona Central oeste', v_zona_id, -17.967884, -67.1193, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle Bautista entre Adolfo Mier/ Zona Central oeste', lat = -17.967884, lon = -67.1193, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Corazon de Jesus' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Corazon de Jesus', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Pantaleon Dalence 1' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Pantaleon Dalence 1', 'Calle 6 de Octubre esq. Avenida Villarroel Zona Central', v_zona_id, -17.95967, -67.110077, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle 6 de Octubre esq. Avenida Villarroel Zona Central', lat = -17.95967, lon = -67.110077, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Socavon' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Socavon', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Rodolfo Soria Galvarro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Rodolfo Soria Galvarro', 'Central / Calle Murguía N°830 entre Washington   y Presidente Montes', v_zona_id, -17.971315, -67.116244, 'DISTRITO 1', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central / Calle Murguía N°830 entre Washington   y Presidente Montes', lat = -17.971315, lon = -67.116244, distrito = 'DISTRITO 1', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'La Aurora' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('La Aurora', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jacinto Rodriguez (La Aurora)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jacinto Rodriguez (La Aurora)', 'Av. Vaca Esq. J. Canecas (Urb. Aurora)', v_zona_id, -17.912963, -67.127572, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Vaca Esq. J. Canecas (Urb. Aurora)', lat = -17.912963, lon = -67.127572, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Pedro de Cochiraya Los Pinos' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Pedro de Cochiraya Los Pinos', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Franz Tamayo (Los Pinos)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Franz Tamayo (Los Pinos)', 'Urb. Los Pinos', v_zona_id, -17.925319, -67.130245, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Los Pinos', lat = -17.925319, lon = -67.130245, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cochiraya Norte II' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cochiraya Norte II', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Oscar Unzaga De La Vega' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Oscar Unzaga De La Vega', 'Av. Tomas Barron, Zenon Dalence y Alejo Calatayud', v_zona_id, -17.942457, -67.114255, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Tomas Barron, Zenon Dalence y Alejo Calatayud', lat = -17.942457, lon = -67.114255, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 18)
        FOR i IN 1..18 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Coop Tierras Y Casas Comibol' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Coop Tierras Y Casas Comibol', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Ejercito Nacional' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Ejercito Nacional', 'Calles: Tte. Leon Esq. Soria Galvarro', v_zona_id, -17.947195, -67.114686, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Tte. Leon Esq. Soria Galvarro', lat = -17.947195, lon = -67.114686, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 13)
        FOR i IN 1..13 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Coop Tierras Y Casas Comibol' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Coop Tierras Y Casas Comibol', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE '(Cárcel) Penal San Pedro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('(Cárcel) Penal San Pedro', 'Calles: La Paz y Tte. Leon', v_zona_id, -17.94727, -67.113996, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: La Paz y Tte. Leon', lat = -17.94727, lon = -67.113996, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Coop Tierras Y Casas Comibol' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Coop Tierras Y Casas Comibol', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. John F. Kennedy' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. John F. Kennedy', 'Av. del Maestro Prol. Galleguillos y Sanjinez', v_zona_id, -17.951101, -67.116768, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. del Maestro Prol. Galleguillos y Sanjinez', lat = -17.951101, lon = -67.116768, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 17)
        FOR i IN 1..17 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Alto Oruro Norte' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Alto Oruro Norte', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Juan Velez de Cordoba (Inca Pozo).' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Juan Velez de Cordoba (Inca Pozo).', 'Calles: Tte. Leon, Esq. Enrique Collazos (Urb. Inca Pozo)', v_zona_id, -17.94282, -67.121878, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Tte. Leon, Esq. Enrique Collazos (Urb. Inca Pozo)', lat = -17.94282, lon = -67.121878, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 6)
        FOR i IN 1..6 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Coop Tierras Y Casas Comibol' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Coop Tierras Y Casas Comibol', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Inst. Normal Superior Angel Mendoza J.' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Inst. Normal Superior Angel Mendoza J.', 'Av. San Jose, Prol. Beni y Prol Corneta Mamani', v_zona_id, -17.951396, -67.115576, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. San Jose, Prol. Beni y Prol Corneta Mamani', lat = -17.951396, lon = -67.115576, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 13)
        FOR i IN 1..13 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cooperativa Villa Fatima' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cooperativa Villa Fatima', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Facultad de Medicina' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Facultad de Medicina', 'Av. San Jose y Nor Lipez', v_zona_id, -17.957916, -67.121737, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. San Jose y Nor Lipez', lat = -17.957916, lon = -67.121737, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Rumi Campana' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Rumi Campana', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Guido Villagomez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Guido Villagomez', 'Av. San Jose (Final)', v_zona_id, -17.956903, -67.123541, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. San Jose (Final)', lat = -17.956903, lon = -67.123541, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cochiraya Norte II' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cochiraya Norte II', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Tomas Barron' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Tomas Barron', 'Calles:  Juan Jose Torrez, Av. Tomas Barron y Heroinas', v_zona_id, -17.937929, -67.115898, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  Juan Jose Torrez, Av. Tomas Barron y Heroinas', lat = -17.937929, lon = -67.115898, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 14)
        FOR i IN 1..14 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cochiraya Norte II' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cochiraya Norte II', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Oscar Unzaga De La Vega II' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Oscar Unzaga De La Vega II', 'Calles: A, 10 y 11 (Zona Norte)', v_zona_id, -17.940771, -67.114886, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: A, 10 y 11 (Zona Norte)', lat = -17.940771, lon = -67.114886, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cala Caja Dora Halkyer' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cala Caja Dora Halkyer', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Marcelo Quiroga Santa Cruz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Marcelo Quiroga Santa Cruz', 'Urb. San Pedro, Calles E , III y VI (Salida a La Paz)', v_zona_id, -17.924166, -67.120338, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. San Pedro, Calles E , III y VI (Salida a La Paz)', lat = -17.924166, lon = -67.120338, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 17)
        FOR i IN 1..17 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cala Caja Dora Halkyer' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cala Caja Dora Halkyer', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Cristo el Salvador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Cristo el Salvador', '', v_zona_id, -17.919276, -67.125722, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = '', lat = -17.919276, lon = -67.125722, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Coop Tierras Y Casas Comibol' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Coop Tierras Y Casas Comibol', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. John Fitzgerald Kennedy 2' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. John Fitzgerald Kennedy 2', 'Calle: Sanjines entre Juan Lechin Oquendo y Av.    del Maestro/Zona Norte/ Barrio las Lomas', v_zona_id, -17.95066, -67.117006, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle: Sanjines entre Juan Lechin Oquendo y Av.    del Maestro/Zona Norte/ Barrio las Lomas', lat = -17.95066, lon = -67.117006, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Santiago' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Santiago', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Fidel Alejandro Castro Ruz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Fidel Alejandro Castro Ruz', 'Urbanizacion Santiago y Calle S', v_zona_id, -17.906344, -67.129187, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urbanizacion Santiago y Calle S', lat = -17.906344, lon = -67.129187, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Pedro de Cochiraya Los Pinos' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Pedro de Cochiraya Los Pinos', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Carlos Villegas Quiroga' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Carlos Villegas Quiroga', 'Av. Nor Carangas, calle Fernández entre   Av. 10 de Mayo y calle San Martin', v_zona_id, -17.917038, -67.135909, 'DISTRITO 2', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Nor Carangas, calle Fernández entre   Av. 10 de Mayo y calle San Martin', lat = -17.917038, lon = -67.135909, distrito = 'DISTRITO 2', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reformulacion El Jardin I' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reformulacion El Jardin I', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Inst. De Aprendizaje Industrial   I.A.I.' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Inst. De Aprendizaje Industrial   I.A.I.', 'Av. 6 de Agosto, Esq. Campo Jordan', v_zona_id, -17.954654, -67.104025, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. 6 de Agosto, Esq. Campo Jordan', lat = -17.954654, lon = -67.104025, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Carlos Urquidi' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Carlos Urquidi', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Kantuta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Kantuta', 'Calles:  4, B y  C  (Barrio Kantuta)', v_zona_id, -17.947948, -67.104795, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  4, B y  C  (Barrio Kantuta)', lat = -17.947948, lon = -67.104795, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Huajara' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Huajara', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Huajara' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Huajara', 'Urb. Huajara III (Mercado Maria Ayma)', v_zona_id, -17.943086, -67.09353, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Huajara III (Mercado Maria Ayma)', lat = -17.943086, lon = -67.09353, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 21)
        FOR i IN 1..21 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Sebastian Pagador' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Sebastian Pagador', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Facultad Técnica' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Facultad Técnica', 'Calles: Potosi, Santa Cruz y Beni', v_zona_id, -17.95388, -67.10745, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Potosi, Santa Cruz y Beni', lat = -17.95388, lon = -67.10745, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 15)
        FOR i IN 1..15 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Sebastian Pagador' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Sebastian Pagador', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'CEMEI' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('CEMEI', 'Calles: Beni, Av. Pagador y Potosi', v_zona_id, -17.952344, -67.106098, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Beni, Av. Pagador y Potosi', lat = -17.952344, lon = -67.106098, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Sebastian Pagador' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Sebastian Pagador', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Francisco Fajardo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Francisco Fajardo', 'Calles: Galleguillos, Av. 6 de Octubre y Cap. Ustarez', v_zona_id, -17.950996, -67.109775, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Galleguillos, Av. 6 de Octubre y Cap. Ustarez', lat = -17.950996, lon = -67.109775, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Sebastian Pagador' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Sebastian Pagador', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Melvin Jones' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Melvin Jones', 'Calles: Corneta Mamani Esq. Cap. Ustarez', v_zona_id, -17.950327, -67.110565, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Corneta Mamani Esq. Cap. Ustarez', lat = -17.950327, lon = -67.110565, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Re Actualizacion Norte Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Re Actualizacion Norte Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Sebastian Pagador(Primario)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Sebastian Pagador(Primario)', 'Calles: Herrera, Tejerina y Av. Brasil', v_zona_id, -17.96687, -67.105029, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Herrera, Tejerina y Av. Brasil', lat = -17.96687, lon = -67.105029, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Re Actualizacion Norte Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Re Actualizacion Norte Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Mixta Ferroviaria' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Mixta Ferroviaria', 'Calle  Ignacio Leon, Esq. Av. Brasil', v_zona_id, -17.964258, -67.104282, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle  Ignacio Leon, Esq. Av. Brasil', lat = -17.964258, lon = -67.104282, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 15)
        FOR i IN 1..15 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '1ro de Mayo' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('1ro de Mayo', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Virgen Del Mar II' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Virgen Del Mar II', 'Calle  J. M. Dalence , Av. Tacna y  Av. Antofagasta', v_zona_id, -17.959117, -67.098214, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle  J. M. Dalence , Av. Tacna y  Av. Antofagasta', lat = -17.959117, lon = -67.098214, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Re Actualizacion Norte Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Re Actualizacion Norte Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Mixto Carmen Guzman De Mier' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Mixto Carmen Guzman De Mier', 'Av. Antofagasta, Av. del Ejercito y Montesinos', v_zona_id, -17.969672, -67.097979, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Antofagasta, Av. del Ejercito y Montesinos', lat = -17.969672, lon = -67.097979, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 25)
        FOR i IN 1..25 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'El Carmen' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('El Carmen', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Santa Rosa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Santa Rosa', 'Calles:  C, 300 y  F (Urb, Santa Rosa)', v_zona_id, -17.971328, -67.079692, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  C, 300 y  F (Urb, Santa Rosa)', lat = -17.971328, lon = -67.079692, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Junta Vecinal Central Vinto' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Junta Vecinal Central Vinto', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Bolivia Vinto' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Bolivia Vinto', 'Av. Simon Boliivar, Sucre y 10 de Febrero (Zona Vinto)', v_zona_id, -17.979577, -67.049984, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Simon Boliivar, Sucre y 10 de Febrero (Zona Vinto)', lat = -17.979577, lon = -67.049984, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 31)
        FOR i IN 1..31 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Bustillos' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Bustillos', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Los Angeles De Nazaria Ignacia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Los Angeles De Nazaria Ignacia', 'Calles: 13 Esq. K (Urb. Bustillos)', v_zona_id, -17.968689, -67.061545, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: 13 Esq. K (Urb. Bustillos)', lat = -17.968689, lon = -67.061545, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'El Carmen' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('El Carmen', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. El Carmen' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. El Carmen', 'Calles: Mario Araoz de La Vega, Antonio   Gallardo y Rafael Bustillos (Urb. El Carmen)', v_zona_id, -17.974665, -67.067343, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Mario Araoz de La Vega, Antonio   Gallardo y Rafael Bustillos (Urb. El Carmen)', lat = -17.974665, lon = -67.067343, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Estrella Belen' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Estrella Belen', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE '(Cárcel) Centro Penitenciario La Merced' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('(Cárcel) Centro Penitenciario La Merced', 'Parada minibus 117, Socamani', v_zona_id, -17.952066, -67.079821, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Parada minibus 117, Socamani', lat = -17.952066, lon = -67.079821, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Municipal Zona Norte I' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Municipal Zona Norte I', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Kantuta II (Josermo Murillo)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Kantuta II (Josermo Murillo)', 'Calles:  7, C  y B', v_zona_id, -17.947144, -67.102, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  7, C  y B', lat = -17.947144, lon = -67.102, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 14)
        FOR i IN 1..14 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Re Actualizacion Norte Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Re Actualizacion Norte Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Inicial Carmen Guzman De Mier' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Inicial Carmen Guzman De Mier', 'Calles: Ignacio Leon (Prolog),  Av. Antofagasta   y Magallanes', v_zona_id, -17.969524, -67.097532, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Ignacio Leon (Prolog),  Av. Antofagasta   y Magallanes', lat = -17.969524, lon = -67.097532, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reposicion Urb. Socamani' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reposicion Urb. Socamani', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Socamani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Socamani', 'Comunidad Socamani', v_zona_id, -17.96745, -67.04722, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Socamani', lat = -17.96745, lon = -67.04722, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 6)
        FOR i IN 1..6 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Re Actualizacion Norte Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Re Actualizacion Norte Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Misael Pacheco Loma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Misael Pacheco Loma', 'Calles: Alborta, Reynaldo. Vazques y Rodriguez', v_zona_id, -17.964079, -67.099918, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Alborta, Reynaldo. Vazques y Rodriguez', lat = -17.964079, lon = -67.099918, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Kasso Ltda' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Kasso Ltda', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. El Kasso   El Progreso' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. El Kasso   El Progreso', 'Urb. El Kasso - Progreso (Vinto Norte)', v_zona_id, -17.972536, -67.045965, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. El Kasso - Progreso (Vinto Norte)', lat = -17.972536, lon = -67.045965, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Santa Ana' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Santa Ana', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Santa Ana I  Arenales' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Santa Ana I  Arenales', 'Urb. Santa Ana I  Arenales  (Nor Este)', v_zona_id, -17.9662, -67.08875, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Santa Ana I  Arenales  (Nor Este)', lat = -17.9662, lon = -67.08875, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Huajara' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Huajara', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Nal. Mixto Huajara Secundario' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Nal. Mixto Huajara Secundario', 'Urb. Huajara I  Av. 3, Av 1 y Calle 2', v_zona_id, -17.947768, -67.091875, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Huajara I  Av. 3, Av 1 y Calle 2', lat = -17.947768, lon = -67.091875, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Fraccionamiento Paticoilla Florida' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Fraccionamiento Paticoilla Florida', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. San Luis' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. San Luis', 'Urb. Santa Ana Ii-B Zona Nor Este', v_zona_id, -17.938943, -67.085674, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Santa Ana Ii-B Zona Nor Este', lat = -17.938943, lon = -67.085674, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Santa Ana I' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Santa Ana I', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Magdalena Postel II' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Magdalena Postel II', 'Urb. Pedro Ferrari (Carretera a Vinto)', v_zona_id, -17.968796, -67.086209, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Pedro Ferrari (Carretera a Vinto)', lat = -17.968796, lon = -67.086209, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Miraflores' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Miraflores', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'CEA Boliviano Alemán' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('CEA Boliviano Alemán', 'Av. A entre calle 10 y 11', v_zona_id, -17.939717, -67.113651, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. A entre calle 10 y 11', lat = -17.939717, lon = -67.113651, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Coop Magisterio LTDA' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Coop Magisterio LTDA', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Avelino Siñani Magisterio' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Avelino Siñani Magisterio', 'Av. Collasuyo Calles Manchego y Franco Vich', v_zona_id, -17.941852, -67.106804, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Collasuyo Calles Manchego y Franco Vich', lat = -17.941852, lon = -67.106804, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 24)
        FOR i IN 1..24 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '27 de Junio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('27 de Junio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Gerardina Lafuente Callejas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Gerardina Lafuente Callejas', 'Kerus Entre Modesta Murillo y Dominga Salamanca', v_zona_id, -17.921015, -67.083544, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Kerus Entre Modesta Murillo y Dominga Salamanca', lat = -17.921015, lon = -67.083544, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Nueva Esperanza M.S.T.' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Nueva Esperanza M.S.T.', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Uru Uru 2' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Uru Uru 2', 'Av. Libertad entre Natalio Palacios y Armando Palmera', v_zona_id, -17.8983, -67.1185, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Libertad entre Natalio Palacios y Armando Palmera', lat = -17.8983, lon = -67.1185, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Miraflores' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Miraflores', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Maria Rosa Quintela' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Maria Rosa Quintela', 'Calle Franz Manchego entre Segundo Encinas   y Héroes del Chaco Zona Norte', v_zona_id, -17.944017, -67.109931, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle Franz Manchego entre Segundo Encinas   y Héroes del Chaco Zona Norte', lat = -17.944017, lon = -67.109931, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Villa Dorina' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Villa Dorina', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E.  Jaime Escalante' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E.  Jaime Escalante', 'Calle Sin Nombre/Zona este/Urbanización Villa Dorina', v_zona_id, -17.93422, -67.099626, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle Sin Nombre/Zona este/Urbanización Villa Dorina', lat = -17.93422, lon = -67.099626, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Cio  1' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Cio  1', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Abya Yala' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Abya Yala', 'Av. Séptima, Norte Manzano B-6 y B-7', v_zona_id, -17.948607, -67.069704, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Séptima, Norte Manzano B-6 y B-7', lat = -17.948607, lon = -67.069704, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Vida Nueva' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Vida Nueva', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Emilio Vasquez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Emilio Vasquez', 'Calle sin nombre', v_zona_id, -17.925575, -67.090555, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle sin nombre', lat = -17.925575, lon = -67.090555, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '22 de Julio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('22 de Julio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. 27 de Julio Huanuni' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. 27 de Julio Huanuni', 'Urb. Plan 2000 Mineros Huanuni', v_zona_id, -17.911647, -67.114917, 'DISTRITO 3', '29')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Plan 2000 Mineros Huanuni', lat = -17.911647, lon = -67.114917, distrito = 'DISTRITO 3', circunscripcion = '29' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Papel Pampa' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Papel Pampa', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Jose Ignacio De Sanjinez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Jose Ignacio De Sanjinez', 'Av. Velasco Galvarro, Tomas Frias y Rengel', v_zona_id, -17.97953, -67.11224, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Velasco Galvarro, Tomas Frias y Rengel', lat = -17.97953, lon = -67.11224, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 13)
        FOR i IN 1..13 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Papel Pampa' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Papel Pampa', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Mixto Bolivia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Mixto Bolivia', 'Calles: Tomas Frias, Av. 6 de Octubre y Soria Galvarro', v_zona_id, -17.980394, -67.116597, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Tomas Frias, Av. 6 de Octubre y Soria Galvarro', lat = -17.980394, lon = -67.116597, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Papel Pampa' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Papel Pampa', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Particular Naciones Unidas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Particular Naciones Unidas', 'Calles: Presidente Montes, Av. España y Tomas Frias', v_zona_id, -17.98074, -67.119164, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Presidente Montes, Av. España y Tomas Frias', lat = -17.98074, lon = -67.119164, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 15)
        FOR i IN 1..15 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Papel Pampa' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Papel Pampa', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Marcos Beltran Avila' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Marcos Beltran Avila', 'Calles: Cap. Barriga Esq. Tomas Frias', v_zona_id, -17.980306, -67.123832, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Cap. Barriga Esq. Tomas Frias', lat = -17.980306, lon = -67.123832, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Agua de Castilla' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Agua de Castilla', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Benemeritos De La Patria' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Benemeritos De La Patria', 'Calles: Villazon, Washington y Pje. Camacho', v_zona_id, -17.985442, -67.121503, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Villazon, Washington y Pje. Camacho', lat = -17.985442, lon = -67.121503, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Papel Pampa A' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Papel Pampa A', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Luis Mario Careaga' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Luis Mario Careaga', 'Calles: John F. Kennedy, Av. Pagador y Potosi', v_zona_id, -17.986638, -67.115372, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: John F. Kennedy, Av. Pagador y Potosi', lat = -17.986638, lon = -67.115372, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 27)
        FOR i IN 1..27 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Papel Pampa A' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Papel Pampa A', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Kinder Edith Zamora De Paz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Kinder Edith Zamora De Paz', 'Calles: Potosi Esq. John F. Kennedy', v_zona_id, -17.986544, -67.115864, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Potosi Esq. John F. Kennedy', lat = -17.986544, lon = -67.115864, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reordenamiento Urbano Zona Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reordenamiento Urbano Zona Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. San Ignacio De Loyola' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. San Ignacio De Loyola', 'Calles: San Felipe,  Arica E Iquique', v_zona_id, -17.977486, -67.1033, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: San Felipe,  Arica E Iquique', lat = -17.977486, lon = -67.1033, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 26)
        FOR i IN 1..26 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reordenamiento Urbano Zona Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reordenamiento Urbano Zona Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Jesus de Nazareth' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Jesus de Nazareth', 'Calles: Claudina Teveneth, Arce y Santa Barbara', v_zona_id, -17.979861, -67.098535, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Claudina Teveneth, Arce y Santa Barbara', lat = -17.979861, lon = -67.098535, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 19)
        FOR i IN 1..19 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reordenamiento Urbano Zona Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reordenamiento Urbano Zona Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Oruro Otawa (Primaria)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Oruro Otawa (Primaria)', 'Calles: Junin,  Arica y Av. Tacna', v_zona_id, -17.972266, -67.102582, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Junin,  Arica y Av. Tacna', lat = -17.972266, lon = -67.102582, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 14)
        FOR i IN 1..14 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reordenamiento Urbano Zona Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reordenamiento Urbano Zona Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Centro Educativo Luis Espinal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Centro Educativo Luis Espinal', 'Calles: San Felipe, Av. Tacna y Arica', v_zona_id, -17.976475, -67.104274, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: San Felipe, Av. Tacna y Arica', lat = -17.976475, lon = -67.104274, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Reordenamiento Urbano Zona Este' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Reordenamiento Urbano Zona Este', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Oruro Otawa (Secundaria)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Oruro Otawa (Secundaria)', 'Calles: Peralta Soruco, Bolivar y Adolfo Mier', v_zona_id, -17.974453, -67.09713, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Peralta Soruco, Bolivar y Adolfo Mier', lat = -17.974453, lon = -67.09713, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Isidro' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Isidro', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Movimiento Sin Techo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Movimiento Sin Techo', 'Calles:  22, 80 y 82 (Urb.Pumas Andinos)', v_zona_id, -17.987814, -67.074129, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles:  22, 80 y 82 (Urb.Pumas Andinos)', lat = -17.987814, lon = -67.074129, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 31)
        FOR i IN 1..31 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Miguel' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Miguel', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Niño Quirquincho Feliz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Niño Quirquincho Feliz', 'Av. Juan Mendoza, San Felipe y Aldana', v_zona_id, -17.979379, -67.08994, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Juan Mendoza, San Felipe y Aldana', lat = -17.979379, lon = -67.08994, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Isidro' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Isidro', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. San Isidro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. San Isidro', 'Calle  F Esq. Av. 7 (Urb. San Isidro)', v_zona_id, -17.984997, -67.081552, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle  F Esq. Av. 7 (Urb. San Isidro)', lat = -17.984997, lon = -67.081552, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 15)
        FOR i IN 1..15 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Comunidad Sora' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Comunidad Sora', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Maria  De Nazareth' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Maria  De Nazareth', 'Calle  Jaen (Final Este- Urb. Sora)', v_zona_id, -17.984033, -67.094667, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle  Jaen (Final Este- Urb. Sora)', lat = -17.984033, lon = -67.094667, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Isidro' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Isidro', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. San Juan De Dios' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. San Juan De Dios', 'Urb. Ampliacion San Isidro Villa San Antonio (Vinto Sud)', v_zona_id, -17.984847, -67.064692, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Ampliacion San Isidro Villa San Antonio (Vinto Sud)', lat = -17.984847, lon = -67.064692, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Comunidad Sora' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Comunidad Sora', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Dios Es Amor' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Dios Es Amor', 'Urb. Dios Es Amor - Sora  (Sud Este)', v_zona_id, -17.98909, -67.09901, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urb. Dios Es Amor - Sora  (Sud Este)', lat = -17.98909, lon = -67.09901, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Sindicato Agrario Vinto' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Sindicato Agrario Vinto', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Valle Hermoso   Vinto II' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Valle Hermoso   Vinto II', 'Vinto II', v_zona_id, -18.003207, -67.056712, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Vinto II', lat = -18.003207, lon = -67.056712, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 6)
        FOR i IN 1..6 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Miguel' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Miguel', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Juan Lechin Oquendo 2' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Juan Lechin Oquendo 2', 'Avenida 3 entre Calles A y C', v_zona_id, -17.9777, -67.0796, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Avenida 3 entre Calles A y C', lat = -17.9777, lon = -67.0796, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Rodeo Sora' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Rodeo Sora', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Fred Nuñez Gonzales' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Fred Nuñez Gonzales', 'Av. Pantaleón Dalence, C. Arenales entre C. Quillacollo', v_zona_id, -17.997192, -67.079579, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Pantaleón Dalence, C. Arenales entre C. Quillacollo', lat = -17.997192, lon = -67.079579, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Sindicato Agrario Vinto' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Sindicato Agrario Vinto', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Vichuloma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Vichuloma', 'Plaza Principal de Vichuloma y calle Donato Lopez', v_zona_id, -18.014827, -67.035384, 'DISTRITO 4', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Plaza Principal de Vichuloma y calle Donato Lopez', lat = -18.014827, lon = -67.035384, distrito = 'DISTRITO 4', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Villa Taruma' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Villa Taruma', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Juan Pablo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Juan Pablo', 'Av.  Avaroa, Guatemala y Heroes del Pacifico', v_zona_id, -17.970678, -67.137245, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av.  Avaroa, Guatemala y Heroes del Pacifico', lat = -17.970678, lon = -67.137245, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 18)
        FOR i IN 1..18 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Itos   Las Americas' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Itos   Las Americas', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Uru Uru' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Uru Uru', 'Av. Avaroa  Esq. 1º de Mayo', v_zona_id, -17.976865, -67.133291, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Avaroa  Esq. 1º de Mayo', lat = -17.976865, lon = -67.133291, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Itos   Las Americas' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Itos   Las Americas', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Fundacion Infocal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Fundacion Infocal', 'Calles: 1º de Mayo Esq. Ecuador', v_zona_id, -17.976012, -67.13295, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: 1º de Mayo Esq. Ecuador', lat = -17.976012, lon = -67.13295, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Itos   Las Americas' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Itos   Las Americas', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Kinder Juancito Pinto' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Kinder Juancito Pinto', 'Av. Avaroa Esq. Ecuador', v_zona_id, -17.976305, -67.133363, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Avaroa Esq. Ecuador', lat = -17.976305, lon = -67.133363, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Agua de Castilla' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Agua de Castilla', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Centro Educativo Alcira Cardona' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Centro Educativo Alcira Cardona', 'Calles: Cristobal Colon, Illampu y Armando Rosas', v_zona_id, -17.981628, -67.135431, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Cristobal Colon, Illampu y Armando Rosas', lat = -17.981628, lon = -67.135431, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Cristobal de Chiripujio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Cristobal de Chiripujio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Hijos Del Sol (Plan 500)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Hijos Del Sol (Plan 500)', 'Av. Garcilazo de La Vega, Ñustas y Antisuyo  (Plan 500)', v_zona_id, -17.978302, -67.143191, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Garcilazo de La Vega, Ñustas y Antisuyo  (Plan 500)', lat = -17.978302, lon = -67.143191, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Villa Challacollo' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Villa Challacollo', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal.Mixto Mejillones (V. Challacollo)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal.Mixto Mejillones (V. Challacollo)', 'Av.Juan Envis  (Final) y Narcizo Campero (Villa Challacollo)', v_zona_id, -18.002769, -67.13736, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av.Juan Envis  (Final) y Narcizo Campero (Villa Challacollo)', lat = -18.002769, lon = -67.13736, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Aguas Calientes Magisterio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Aguas Calientes Magisterio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Particular La Salle' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Particular La Salle', 'Calles: America, Bullain y La Salle', v_zona_id, -17.982393, -67.127446, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: America, Bullain y La Salle', lat = -17.982393, lon = -67.127446, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 12)
        FOR i IN 1..12 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'San Cristobal de Chiripujio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('San Cristobal de Chiripujio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Kinder Chiripujio' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Kinder Chiripujio', 'Pje.1, Av. Argentina y Calle Uruguay (Zona Sud)', v_zona_id, -17.974795, -67.138873, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pje.1, Av. Argentina y Calle Uruguay (Zona Sud)', lat = -17.974795, lon = -67.138873, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'U.T.O.' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('U.T.O.', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Hijos Del Sol II' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Hijos Del Sol II', 'Calles: Autonomista Esq.Vicuñas', v_zona_id, -17.983358, -67.137764, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Autonomista Esq.Vicuñas', lat = -17.983358, lon = -67.137764, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Villa Challacollo' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Villa Challacollo', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Facultad de Agronomia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Facultad de Agronomia', 'Calles: Bullain, Pedro Ferrari y Villazon', v_zona_id, -17.995128, -67.137442, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: Bullain, Pedro Ferrari y Villazon', lat = -17.995128, lon = -67.137442, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 6)
        FOR i IN 1..6 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Aguas Calientes Magisterio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Aguas Calientes Magisterio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Carmela Cerruto' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Carmela Cerruto', 'Av. Dehene Esq. Alejandro Tartawoski', v_zona_id, -17.984787, -67.128904, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Dehene Esq. Alejandro Tartawoski', lat = -17.984787, lon = -67.128904, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Villa Challacollo' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Villa Challacollo', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Mejillones II (Secundario)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Mejillones II (Secundario)', 'Calles: T Monje, G. Mistral y  D. Salamanca (Zona Sud)', v_zona_id, -17.998412, -67.13414, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calles: T Monje, G. Mistral y  D. Salamanca (Zona Sud)', lat = -17.998412, lon = -67.13414, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Oruro' || '%' 
       OR 'Oruro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Oruro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona Villa Chiripujio' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona Villa Chiripujio', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Juan Pablo Secundaria' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Juan Pablo Secundaria', 'Sud / Calle Paraguay S/N entre circunvalación    y final Av. Abaroa', v_zona_id, -17.971449, -67.138063, 'DISTRITO 5', '30')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sud / Calle Paraguay S/N entre circunvalación    y final Av. Abaroa', lat = -17.971449, lon = -67.138063, distrito = 'DISTRITO 5', circunscripcion = '30' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Mariscal Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Mariscal Sucre', 'Caracollo', v_zona_id, -17.637287, -67.220159, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caracollo', lat = -17.637287, lon = -67.220159, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 18)
        FOR i IN 1..18 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Simon Bolivar Primario' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Simon Bolivar Primario', 'Caracollo', v_zona_id, -17.648932, -67.207948, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caracollo', lat = -17.648932, lon = -67.207948, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Litoral' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Litoral', 'Caracollo', v_zona_id, -17.637125, -67.218192, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caracollo', lat = -17.637125, lon = -67.218192, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Escuela Superior de Formación de   Maestros Caracollo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Escuela Superior de Formación de   Maestros Caracollo', 'O.T.B Norte Caracollo s/c', v_zona_id, -17.633695, -67.215822, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'O.T.B Norte Caracollo s/c', lat = -17.633695, lon = -67.215822, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Arca de Noe' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Arca de Noe', 'Villa Santa Fé', v_zona_id, -17.534661, -67.144154, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Santa Fé', lat = -17.534661, lon = -67.144154, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Max Fernandez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Max Fernandez', 'Ventilla Pongo', v_zona_id, -17.557479, -67.104532, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ventilla Pongo', lat = -17.557479, lon = -67.104532, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Elizardo Perez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Elizardo Perez', 'Janco Ñuño', v_zona_id, -17.767506, -67.238311, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Janco Ñuño', lat = -17.767506, lon = -67.238311, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4647' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4647', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Productiva' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Productiva', 'Plaza Principal 8 de Diciembre de Localidad de La Joya', v_zona_id, -17.774709, -67.497673, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Plaza Principal 8 de Diciembre de Localidad de La Joya', lat = -17.774709, lon = -67.497673, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 6)
        FOR i IN 1..6 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4645' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4645', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Gualberto Villarroel', 'Vilacara', v_zona_id, -17.844447, -67.608097, 'DISTRITO 107', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Vilacara', lat = -17.844447, lon = -67.608097, distrito = 'DISTRITO 107', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4642' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4642', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Ayacucho' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Ayacucho', 'Sillota Vito', v_zona_id, -17.888126, -67.328313, 'DISTRITO 105', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sillota Vito', lat = -17.888126, lon = -67.328313, distrito = 'DISTRITO 105', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4646' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4646', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Otto Saucedo Rivera' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Otto Saucedo Rivera', 'Sillota Belén', v_zona_id, -17.805843, -67.347371, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sillota Belén', lat = -17.805843, lon = -67.347371, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4644' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4644', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Florencio Alvarado' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Florencio Alvarado', 'Lajma', v_zona_id, -17.891939, -67.672904, 'DISTRITO 108', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Lajma', lat = -17.891939, lon = -67.672904, distrito = 'DISTRITO 108', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4648' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4648', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Alemania' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Alemania', 'Kemalla', v_zona_id, -17.587791, -67.294957, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Kemalla', lat = -17.587791, lon = -67.294957, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4647' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4647', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col.Nal. Simón Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col.Nal. Simón Bolivar', 'Av. Del Estudiante entre 6 de Agosto y Av. Del Poeta.', v_zona_id, -17.796966, -67.655519, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Del Estudiante entre 6 de Agosto y Av. Del Poeta.', lat = -17.796966, lon = -67.655519, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Soledad' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Soledad', 'Comunidad de Soledad', v_zona_id, -17.765961, -67.291405, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad de Soledad', lat = -17.765961, lon = -67.291405, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Sebastian Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Sebastian Pagador', 'Central Huntuta', v_zona_id, -17.522277, -67.325104, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Huntuta', lat = -17.522277, lon = -67.325104, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Franz Tamayo', 'Cruce Ocotavi', v_zona_id, -17.66878, -67.052628, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cruce Ocotavi', lat = -17.66878, lon = -67.052628, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Tupac Amaru' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Tupac Amaru', 'Central Horenco', v_zona_id, -17.717984, -67.096687, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Horenco', lat = -17.717984, lon = -67.096687, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Central Vila Vila A', v_zona_id, -17.558149, -67.361776, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Vila Vila A', lat = -17.558149, lon = -67.361776, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Rene Bernal Escalante' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Rene Bernal Escalante', 'Central Cañohuma', v_zona_id, -17.415157, -67.264999, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Cañohuma', lat = -17.415157, lon = -67.264999, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Tupac Katari' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Tupac Katari', 'Concha Marca', v_zona_id, -17.663627, -67.322946, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Concha Marca', lat = -17.663627, lon = -67.322946, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4647' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4647', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Casimiro Olañeta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Casimiro Olañeta', 'San Antonio de Angulo', v_zona_id, -17.739797, -67.707615, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Antonio de Angulo', lat = -17.739797, lon = -67.707615, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4647' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4647', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Victor Paz Estensoro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Victor Paz Estensoro', 'San Antonio Cruzani', v_zona_id, -17.736926, -67.626847, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Antonio Cruzani', lat = -17.736926, lon = -67.626847, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4646' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4646', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Ancotanga' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Ancotanga', 'Ancotanga', v_zona_id, -17.806199, -67.41251, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ancotanga', lat = -17.806199, lon = -67.41251, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4647' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4647', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Adela Zamudio B' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Adela Zamudio B', 'Comunidad Quimsachata', v_zona_id, -17.795585, -67.610059, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Quimsachata', lat = -17.795585, lon = -67.610059, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4643' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4643', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.Esc. Marcelo Quiroga Santa Cruz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.Esc. Marcelo Quiroga Santa Cruz', 'Burguillos', v_zona_id, -17.954135, -67.358517, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Burguillos', lat = -17.954135, lon = -67.358517, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Chillcani', v_zona_id, -17.59844, -67.068687, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chillcani', lat = -17.59844, lon = -67.068687, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Caihuasi', v_zona_id, -17.633475, -67.031767, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caihuasi', lat = -17.633475, lon = -67.031767, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Jancuhuyo', v_zona_id, -17.67008, -67.087607, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Jancuhuyo', lat = -17.67008, lon = -67.087607, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Caracollo' || '%' 
       OR 'Caracollo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Caracollo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4649' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4649', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. 24 de Julio' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. 24 de Julio', 'Comunidad de Pasto Grande', v_zona_id, -17.720851, -67.187249, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad de Pasto Grande', lat = -17.720851, lon = -67.187249, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'El Choro' || '%' 
       OR 'El Choro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('El Choro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4650' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4650', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Sebastian  Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Sebastian  Pagador', 'El Choro', v_zona_id, -18.35524, -67.11596, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'El Choro', lat = -18.35524, lon = -67.11596, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'El Choro' || '%' 
       OR 'El Choro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('El Choro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4653' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4653', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Crucero Belén' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Crucero Belén', 'Calle Oruro entre Alianza', v_zona_id, -18.203531, -67.159987, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle Oruro entre Alianza', lat = -18.203531, lon = -67.159987, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'El Choro' || '%' 
       OR 'El Choro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('El Choro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4654' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4654', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jose Ballivian' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jose Ballivian', 'San Pedro de Challacollo', v_zona_id, -18.07711, -67.23971, 'DISTRITO 105', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Pedro de Challacollo', lat = -18.07711, lon = -67.23971, distrito = 'DISTRITO 105', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'El Choro' || '%' 
       OR 'El Choro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('El Choro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4651' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4651', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. San Felipe de Chaitavi' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. San Felipe de Chaitavi', 'San Felipe de Chaitavi', v_zona_id, -18.2947, -67.19747, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Felipe de Chaitavi', lat = -18.2947, lon = -67.19747, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'El Choro' || '%' 
       OR 'El Choro' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('El Choro', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4652' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4652', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Rancho Grande' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Rancho Grande', 'Rancho Grande', v_zona_id, -18.28041, -67.1244, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Rancho Grande', lat = -18.28041, lon = -67.1244, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4660' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4660', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Teniente Jose Rosendo Bullain Renjel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Teniente Jose Rosendo Bullain Renjel', 'Calle Simon Bolivar y Alto de La Alianza.', v_zona_id, -17.977962, -67.008915, 'DISTRITO 12', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle Simon Bolivar y Alto de La Alianza.', lat = -17.977962, lon = -67.008915, distrito = 'DISTRITO 12', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4664' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4664', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Central Paria' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Central Paria', 'Paria', v_zona_id, -17.823062, -67.01921, 'DISTRITO 11', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Paria', lat = -17.823062, lon = -67.01921, distrito = 'DISTRITO 11', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4664' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4664', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Eduardo Avaroa', 'Guardaña', v_zona_id, -17.905526, -66.934784, 'DISTRITO 11', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Guardaña', lat = -17.905526, lon = -66.934784, distrito = 'DISTRITO 11', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4666' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4666', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Mariscal Sucre Tolapalca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Mariscal Sucre Tolapalca', 'Tolapalca', v_zona_id, -17.8547, -66.84191, 'DISTRITO 10', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tolapalca', lat = -17.8547, lon = -66.84191, distrito = 'DISTRITO 10', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4659' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4659', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Eduardo Avaroa', 'Huayña Pasto Grande', v_zona_id, -18.054214, -66.960224, 'DISTRITO 14', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huayña Pasto Grande', lat = -18.054214, lon = -66.960224, distrito = 'DISTRITO 14', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4657' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4657', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Simon Bolivar', 'Lequepalca', v_zona_id, -17.631608, -66.958543, 'DISTRITO 8', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Lequepalca', lat = -17.631608, lon = -66.958543, distrito = 'DISTRITO 8', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4667' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4667', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Mixto Soracachi' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Mixto Soracachi', 'Soracachi', v_zona_id, -17.767945, -67.028595, 'DISTRITO 7', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Soracachi', lat = -17.767945, lon = -67.028595, distrito = 'DISTRITO 7', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4663' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4663', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Iruma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Iruma', 'Iruma', v_zona_id, -17.826341, -66.956043, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Iruma', lat = -17.826341, lon = -66.956043, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4664' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4664', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Cachi Cachi' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Cachi Cachi', 'Cachi Cachi', v_zona_id, -17.928062, -66.899878, 'DISTRITO 11', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cachi Cachi', lat = -17.928062, lon = -66.899878, distrito = 'DISTRITO 11', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4668' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4668', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Simon Bolivar', 'Micayani', v_zona_id, -17.666663, -66.917065, 'DISTRITO 9', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Micayani', lat = -17.666663, lon = -66.917065, distrito = 'DISTRITO 9', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4664' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4664', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Seccional San Juan Pampa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Seccional San Juan Pampa', 'San Juan Pampa', v_zona_id, -17.870706, -67.072065, 'DISTRITO 11', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Juan Pampa', lat = -17.870706, lon = -67.072065, distrito = 'DISTRITO 11', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4666' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4666', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Carlos Beltran Morales' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Carlos Beltran Morales', 'Banderani', v_zona_id, -17.845472, -66.750449, 'DISTRITO 10', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Banderani', lat = -17.845472, lon = -66.750449, distrito = 'DISTRITO 10', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4664' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4664', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Elizardo Perez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Elizardo Perez', 'Jachuyo', v_zona_id, -17.949529, -66.926156, 'DISTRITO 11', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Jachuyo', lat = -17.949529, lon = -66.926156, distrito = 'DISTRITO 11', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4667' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4667', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Jatita' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Jatita', 'Jatita', v_zona_id, -17.75003, -67.151762, 'DISTRITO 7', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Jatita', lat = -17.75003, lon = -67.151762, distrito = 'DISTRITO 7', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4666' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4666', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Litoral' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Litoral', 'Collpa', v_zona_id, -17.887572, -66.867117, 'DISTRITO 10', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Collpa', lat = -17.887572, lon = -66.867117, distrito = 'DISTRITO 10', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4659' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4659', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. K''Asa Huasa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. K''Asa Huasa', 'K Asa Huasa', v_zona_id, -18.040578, -67.018092, 'DISTRITO 14', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'K Asa Huasa', lat = -18.040578, lon = -67.018092, distrito = 'DISTRITO 14', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4665' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4665', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Seccional Condorchinoca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Seccional Condorchinoca', 'Condorchinoca', v_zona_id, -17.817094, -66.923884, 'DISTRITO 2', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Condorchinoca', lat = -17.817094, lon = -66.923884, distrito = 'DISTRITO 2', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4666' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4666', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Multigrado Cullcupampa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Multigrado Cullcupampa', 'Central Cullcupampa', v_zona_id, -17.811687, -66.845811, 'DISTRITO 10', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Cullcupampa', lat = -17.811687, lon = -66.845811, distrito = 'DISTRITO 10', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4667' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4667', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Calapata' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Calapata', 'Calapata', v_zona_id, -17.7409, -66.9822, 'DISTRITO 7', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calapata', lat = -17.7409, lon = -66.9822, distrito = 'DISTRITO 7', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4657' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4657', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Mcal. Antonio Jose De Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Mcal. Antonio Jose De Sucre', 'Cruce Cohani', v_zona_id, -17.663874, -66.994121, 'DISTRITO 8', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cruce Cohani', lat = -17.663874, lon = -66.994121, distrito = 'DISTRITO 8', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4667' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4667', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. Esc. Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. Esc. Simon Bolivar', 'Pisaqueri', v_zona_id, -17.778003, -66.885789, 'DISTRITO 7', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pisaqueri', lat = -17.778003, lon = -66.885789, distrito = 'DISTRITO 7', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4655' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4655', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Nacional Mejillones' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Nacional Mejillones', 'Challapampita', v_zona_id, -17.8675, -67.1331, 'DISTRITO 3', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challapampita', lat = -17.8675, lon = -67.1331, distrito = 'DISTRITO 3', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Paria' || '%' 
       OR 'Paria' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Paria', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4664' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4664', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Obrajes' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Obrajes', 'Sin zona, sin calle', v_zona_id, -17.822449, -66.994372, 'DISTRITO 11', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sin zona, sin calle', lat = -17.822449, lon = -66.994372, distrito = 'DISTRITO 11', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4671' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4671', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Republica Argentina' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Republica Argentina', 'Challapata', v_zona_id, -18.899746, -66.773622, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challapata', lat = -18.899746, lon = -66.773622, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 16)
        FOR i IN 1..16 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4671' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4671', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Eduardo Avaroa', 'Challapata', v_zona_id, -18.899624, -66.774022, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challapata', lat = -18.899624, lon = -66.774022, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 14)
        FOR i IN 1..14 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4671' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4671', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. San Juan de Dios' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. San Juan de Dios', 'Challapata', v_zona_id, -18.89851, -66.775223, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challapata', lat = -18.89851, lon = -66.775223, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4671' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4671', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Mons. Ricardo Beni Moro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Mons. Ricardo Beni Moro', 'Challapata', v_zona_id, -18.896504, -66.771378, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challapata', lat = -18.896504, lon = -66.771378, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 11)
        FOR i IN 1..11 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4671' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4671', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Antofagasta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Antofagasta', 'Challapata', v_zona_id, -18.904308, -66.760152, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challapata', lat = -18.904308, lon = -66.760152, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nemecio Barrientos' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nemecio Barrientos', 'Cacachaca', v_zona_id, -18.816243, -66.41406, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cacachaca', lat = -18.816243, lon = -66.41406, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4670' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4670', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Gualberto Villarroel', 'Culta', v_zona_id, -19.147567, -66.178981, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Culta', lat = -19.147567, lon = -66.178981, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4670' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4670', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Simon Bolivar', 'Cruce Culta', v_zona_id, -19.070371, -66.206338, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cruce Culta', lat = -19.070371, lon = -66.206338, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4672' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4672', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. German Busch', 'Ancacato', v_zona_id, -18.839759, -66.646285, 'DISTRITO 2', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ancacato', lat = -18.839759, lon = -66.646285, distrito = 'DISTRITO 2', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Huancarani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Huancarani', 'Carretera a Uncía Plaza 6 de Agosto', v_zona_id, -18.789828, -66.646743, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Carretera a Uncía Plaza 6 de Agosto', lat = -18.789828, lon = -66.646743, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4673' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4673', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Huancane' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Huancane', 'Huancané', v_zona_id, -18.70498, -66.87584, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huancané', lat = -18.70498, lon = -66.87584, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4670' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4670', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Tolapalca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Tolapalca', 'Thola Palca', v_zona_id, -19.126653, -66.410092, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Thola Palca', lat = -19.126653, lon = -66.410092, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Churacani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Churacani', 'Machoca Churacani', v_zona_id, -18.881679, -66.687638, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Machoca Churacani', lat = -18.881679, lon = -66.687638, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Cruce Aguas Calientes' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Cruce Aguas Calientes', 'Central Aguas Calientes', v_zona_id, -18.745821, -66.584821, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Aguas Calientes', lat = -18.745821, lon = -66.584821, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Wilañeque' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Wilañeque', 'Uru Murato Wilañeque', v_zona_id, -18.82302, -66.878494, 'DISTRITO 101', '3')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Uru Murato Wilañeque', lat = -18.82302, lon = -66.878494, distrito = 'DISTRITO 101', circunscripcion = '3' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Uru Cayachata', v_zona_id, -18.819812, -66.850836, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Uru Cayachata', lat = -18.819812, lon = -66.850836, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4670' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4670', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Cochuyo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Cochuyo', 'Cochuyo (Ayllu Collana)', v_zona_id, -19.045902, -66.192687, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cochuyo (Ayllu Collana)', lat = -19.045902, lon = -66.192687, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Chiritambo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Chiritambo', 'Chiritambo', v_zona_id, -18.537206, -66.665736, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chiritambo', lat = -18.537206, lon = -66.665736, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Cusumi' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Cusumi', 'Cusumi', v_zona_id, -18.8013, -66.5843, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cusumi', lat = -18.8013, lon = -66.5843, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E.Jancoñuño' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E.Jancoñuño', 'Jancoñuño', v_zona_id, -18.8614, -66.6261, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Jancoñuño', lat = -18.8614, lon = -66.6261, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Río Verde' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Río Verde', 'Comunidad Río Verde', v_zona_id, -18.731392, -66.679273, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Río Verde', lat = -18.731392, lon = -66.679273, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Challapata' || '%' 
       OR 'Challapata' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Challapata', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4669' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4669', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Catavicollo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Catavicollo', 'Comunidad Sede Central  Challapampa Distrito    Indigena Norte Condo', v_zona_id, -18.940095, -66.558454, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Sede Central  Challapampa Distrito    Indigena Norte Condo', lat = -18.940095, lon = -66.558454, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santuario de Quillacas' || '%' 
       OR 'Santuario de Quillacas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santuario de Quillacas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4675' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4675', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Santuario de Quillacas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Santuario de Quillacas', 'Santuario de Quillacas', v_zona_id, -19.231988, -66.940355, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Santuario de Quillacas', lat = -19.231988, lon = -66.940355, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santuario de Quillacas' || '%' 
       OR 'Santuario de Quillacas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santuario de Quillacas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4674' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4674', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Mixto Sevaruyo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Mixto Sevaruyo', 'Sevaruyo', v_zona_id, -19.36308, -66.8639, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sevaruyo', lat = -19.36308, lon = -66.8639, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santuario de Quillacas' || '%' 
       OR 'Santuario de Quillacas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santuario de Quillacas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4674' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4674', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Soraga' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Soraga', 'Soraga', v_zona_id, -19.37804, -66.81366, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Soraga', lat = -19.37804, lon = -66.81366, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4679' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4679', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col.  Jose Trifiro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col.  Jose Trifiro', 'Corque', v_zona_id, -18.350817, -67.681691, 'DISTRITO 1', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Corque', lat = -18.350817, lon = -67.681691, distrito = 'DISTRITO 1', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 8)
        FOR i IN 1..8 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4688' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4688', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Rafael Pabon' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Rafael Pabon', 'San José de Cala', v_zona_id, -18.610663, -67.867483, 'DISTRITO 21', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San José de Cala', lat = -18.610663, lon = -67.867483, distrito = 'DISTRITO 21', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4689' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4689', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Proyecto Cristian Childrens' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Proyecto Cristian Childrens', 'Opoqueri', v_zona_id, -18.540517, -67.903616, 'DISTRITO 22', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Opoqueri', lat = -18.540517, lon = -67.903616, distrito = 'DISTRITO 22', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4692' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4692', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. San Antonio' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. San Antonio', 'San Antonio de Nor Cala', v_zona_id, -18.422677, -67.964854, 'DISTRITO 24', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Antonio de Nor Cala', lat = -18.422677, lon = -67.964854, distrito = 'DISTRITO 24', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4699' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4699', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. German Busch', 'Payoco', v_zona_id, -18.191658, -67.632397, 'DISTRITO 7', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Payoco', lat = -18.191658, lon = -67.632397, distrito = 'DISTRITO 7', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4676' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4676', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Ismael Montes' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Ismael Montes', 'Caracota', v_zona_id, -18.256857, -67.630156, 'DISTRITO 8', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caracota', lat = -18.256857, lon = -67.630156, distrito = 'DISTRITO 8', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4693' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4693', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Nucleo Jancocala' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Nucleo Jancocala', 'Janko Kala', v_zona_id, -18.40875, -67.63593, 'DISTRITO 12', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Janko Kala', lat = -18.40875, lon = -67.63593, distrito = 'DISTRITO 12', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4698' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4698', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Franz Tamayo', 'Pomata', v_zona_id, -18.343335, -67.929603, 'DISTRITO 26', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pomata', lat = -18.343335, lon = -67.929603, distrito = 'DISTRITO 26', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4684' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4684', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Franz Tamayo   Villa Esperanza' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Franz Tamayo   Villa Esperanza', 'Villa Esperanza', v_zona_id, -18.693875, -67.796685, 'DISTRITO 18', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Esperanza', lat = -18.693875, lon = -67.796685, distrito = 'DISTRITO 18', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4686' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4686', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Huaylloco' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Huaylloco', 'San Pedro de Huaylloco', v_zona_id, -18.62654, -67.60744, 'DISTRITO 17', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Pedro de Huaylloco', lat = -18.62654, lon = -67.60744, distrito = 'DISTRITO 17', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4701' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4701', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Villa Tarucachi' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Villa Tarucachi', 'Villa Tarucachi', v_zona_id, -18.173583, -67.695762, 'DISTRITO 6', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Tarucachi', lat = -18.173583, lon = -67.695762, distrito = 'DISTRITO 6', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4687' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4687', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Quita Quita' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Quita Quita', 'Laca Laca Quita Quita', v_zona_id, -18.57433, -67.59264, 'DISTRITO 15', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Laca Laca Quita Quita', lat = -18.57433, lon = -67.59264, distrito = 'DISTRITO 15', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4680' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4680', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Villa Copacabana' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Villa Copacabana', 'Co.Central V.Copacabana', v_zona_id, -18.33602, -67.58656, 'DISTRITO 10', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Co.Central V.Copacabana', lat = -18.33602, lon = -67.58656, distrito = 'DISTRITO 10', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4690' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4690', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Seccional Villa Nueva' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Seccional Villa Nueva', 'Villa Nueva', v_zona_id, -18.50015, -67.52446, 'DISTRITO 14', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Nueva', lat = -18.50015, lon = -67.52446, distrito = 'DISTRITO 14', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4691' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4691', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Central Andapata Lupe' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Central Andapata Lupe', 'Andapata Lupe', v_zona_id, -18.572966, -67.800815, 'DISTRITO 19', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Andapata Lupe', lat = -18.572966, lon = -67.800815, distrito = 'DISTRITO 19', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4700' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4700', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Humamarca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Humamarca', 'Humamarca', v_zona_id, -18.259642, -67.931044, 'DISTRITO 5', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Humamarca', lat = -18.259642, lon = -67.931044, distrito = 'DISTRITO 5', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4697' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4697', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Condoriri' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Condoriri', 'Condoriri (Ayllu Copiasa)', v_zona_id, -18.284498, -67.870612, 'DISTRITO 3', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Condoriri (Ayllu Copiasa)', lat = -18.284498, lon = -67.870612, distrito = 'DISTRITO 3', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4696' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4696', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Seccional Villa Remedios' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Seccional Villa Remedios', 'Villa Remedios', v_zona_id, -18.34178, -67.53616, 'DISTRITO 11', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Remedios', lat = -18.34178, lon = -67.53616, distrito = 'DISTRITO 11', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Corque' || '%' 
       OR 'Corque' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Corque', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4682' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4682', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Huayllapacha' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Huayllapacha', 'Huayllapacha', v_zona_id, -18.208978, -67.783669, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huayllapacha', lat = -18.208978, lon = -67.783669, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Choquecota' || '%' 
       OR 'Choquecota' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Choquecota', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4702' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4702', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jose Ballivian' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jose Ballivian', 'Choquecota', v_zona_id, -18.09751, -67.89426, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Choquecota', lat = -18.09751, lon = -67.89426, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Choquecota' || '%' 
       OR 'Choquecota' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Choquecota', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4702' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4702', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Andapata' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Andapata', 'Andapata', v_zona_id, -18.249368, -67.980192, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Andapata', lat = -18.249368, lon = -67.980192, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Curahuara de Carangas' || '%' 
       OR 'Curahuara de Carangas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Curahuara de Carangas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4705' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4705', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Elizardo Pérez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Elizardo Pérez', 'Curahuara de Carangas', v_zona_id, -17.839138, -68.413343, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Curahuara de Carangas', lat = -17.839138, lon = -68.413343, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 10)
        FOR i IN 1..10 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Curahuara de Carangas' || '%' 
       OR 'Curahuara de Carangas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Curahuara de Carangas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4708' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4708', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Bolivia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Bolivia', 'Sajama', v_zona_id, -18.136259, -68.974164, 'DISTRITO 6', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sajama', lat = -18.136259, lon = -68.974164, distrito = 'DISTRITO 6', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Curahuara de Carangas' || '%' 
       OR 'Curahuara de Carangas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Curahuara de Carangas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4709' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4709', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Hacia El Mar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Hacia El Mar', 'Caripe', v_zona_id, -18.00538, -68.83837, 'DISTRITO 5', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caripe', lat = -18.00538, lon = -68.83837, distrito = 'DISTRITO 5', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Curahuara de Carangas' || '%' 
       OR 'Curahuara de Carangas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Curahuara de Carangas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4707' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4707', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Litoral B' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Litoral B', 'Lagunas', v_zona_id, -18.2223, -68.93645, 'DISTRITO 7', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Lagunas', lat = -18.2223, lon = -68.93645, distrito = 'DISTRITO 7', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4714' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4714', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Nucleo Escolar Titiri' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Nucleo Escolar Titiri', 'Titiri', v_zona_id, -18.38792, -68.33176, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Titiri', lat = -18.38792, lon = -68.33176, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4714' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4714', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Asuncion De Huajrire' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Asuncion De Huajrire', 'Huajriri', v_zona_id, -18.21539, -68.37857, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huajriri', lat = -18.21539, lon = -68.37857, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4711' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4711', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Porvenir' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Porvenir', 'Chachacomani', v_zona_id, -18.35423, -68.94597, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chachacomani', lat = -18.35423, lon = -68.94597, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4714' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4714', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Eduardo Avaroa', 'Asunción de Laca Laca', v_zona_id, -18.012852, -67.94076, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Asunción de Laca Laca', lat = -18.012852, lon = -67.94076, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4713' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4713', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Nacional Cosapa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Nacional Cosapa', 'Calle Caracollo entre Virgen Rosario', v_zona_id, -18.177304, -68.709266, 'DISTRITO 3', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calle Caracollo entre Virgen Rosario', lat = -18.177304, lon = -68.709266, distrito = 'DISTRITO 3', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4712' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4712', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Central Turco' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Central Turco', 'Turco', v_zona_id, -18.18156, -68.19347, 'DISTRITO 1', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Turco', lat = -18.18156, lon = -68.19347, distrito = 'DISTRITO 1', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4714' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4714', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Gualberto Villarroel   Iruni' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Gualberto Villarroel   Iruni', 'Iruni', v_zona_id, -18.60372, -68.5331, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Iruni', lat = -18.60372, lon = -68.5331, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4714' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4714', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Nuevo Porvenir' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Nuevo Porvenir', 'Crucero', v_zona_id, -18.343012, -68.627605, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Crucero', lat = -18.343012, lon = -68.627605, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Turco' || '%' 
       OR 'Turco' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Turco', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4711' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4711', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Macaya', v_zona_id, -18.53774, -68.945408, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Macaya', lat = -18.53774, lon = -68.945408, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huachacalla' || '%' 
       OR 'Huachacalla' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huachacalla', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4715' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4715', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Fe y Alegria' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Fe y Alegria', 'Huachacalla', v_zona_id, -18.79467, -68.263726, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huachacalla', lat = -18.79467, lon = -68.263726, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Escara' || '%' 
       OR 'Escara' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Escara', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4717' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4717', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Franz Tamayo', 'Escara', v_zona_id, -18.858439, -68.169795, 'DISTRITO 1', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Escara', lat = -18.858439, lon = -68.169795, distrito = 'DISTRITO 1', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Escara' || '%' 
       OR 'Escara' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Escara', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4718' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4718', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal de Payrumani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal de Payrumani', 'Payrumani del Litoral - Plaza principal', v_zona_id, -18.808816, -68.20293, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Payrumani del Litoral - Plaza principal', lat = -18.808816, lon = -68.20293, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Escara' || '%' 
       OR 'Escara' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Escara', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4720' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4720', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Centro Berlin', v_zona_id, -18.588613, -68.239908, 'DISTRITO 5', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Centro Berlin', lat = -18.588613, lon = -68.239908, distrito = 'DISTRITO 5', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Cruz de Machacamarca' || '%' 
       OR 'Cruz de Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Cruz de Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4723' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4723', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Simón Bolívar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Simón Bolívar', 'Cruz de Machacamarca', v_zona_id, -18.770001, -68.314393, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cruz de Machacamarca', lat = -18.770001, lon = -68.314393, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Cruz de Machacamarca' || '%' 
       OR 'Cruz de Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Cruz de Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4722' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4722', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal de Florida' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal de Florida', 'Plaza de Localidad de Florida', v_zona_id, -18.803583, -68.347947, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Plaza de Localidad de Florida', lat = -18.803583, lon = -68.347947, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Cruz de Machacamarca' || '%' 
       OR 'Cruz de Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Cruz de Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4724' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4724', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal de Huayllas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal de Huayllas', 'Huayllas - Plaza principal 1 de Octubre', v_zona_id, -18.772176, -68.277553, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huayllas - Plaza principal 1 de Octubre', lat = -18.772176, lon = -68.277553, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Cruz de Machacamarca' || '%' 
       OR 'Cruz de Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Cruz de Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4724' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4724', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Avaroa', v_zona_id, -18.738113, -68.315736, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Avaroa', lat = -18.738113, lon = -68.315736, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Yunguyo del Litoral' || '%' 
       OR 'Yunguyo del Litoral' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Yunguyo del Litoral', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4725' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4725', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jose Ballivian' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jose Ballivian', 'Yunguyo del Litoral', v_zona_id, -18.852664, -68.318899, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Yunguyo del Litoral', lat = -18.852664, lon = -68.318899, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Esmeralda' || '%' 
       OR 'Esmeralda' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Esmeralda', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4729' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4729', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Esmeralda' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Esmeralda', 'Localidad de Esmeralda', v_zona_id, -18.846325, -68.283665, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Localidad de Esmeralda', lat = -18.846325, lon = -68.283665, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Esmeralda' || '%' 
       OR 'Esmeralda' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Esmeralda', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4727' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4727', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Pedro Domingo Murillo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Pedro Domingo Murillo', 'Romero Pampa', v_zona_id, -18.913628, -68.208959, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Romero Pampa', lat = -18.913628, lon = -68.208959, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Esmeralda' || '%' 
       OR 'Esmeralda' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Esmeralda', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4728' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4728', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Peña Peñani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Peña Peñani', 'Peña Peñani', v_zona_id, -18.928932, -67.939841, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Peña Peñani', lat = -18.928932, lon = -67.939841, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Esmeralda' || '%' 
       OR 'Esmeralda' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Esmeralda', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4726' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4726', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Sebastian Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Sebastian Pagador', 'Belén', v_zona_id, -18.882432, -68.252786, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Belén', lat = -18.882432, lon = -68.252786, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Ismael Montes' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Ismael Montes', 'Villa Poopo', v_zona_id, -18.37966, -66.96783, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Poopo', lat = -18.37966, lon = -66.96783, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 13)
        FOR i IN 1..13 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Eduardo Avaroa', 'Tolapampa', v_zona_id, -18.28933, -66.99586, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tolapampa', lat = -18.28933, lon = -66.99586, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Hernando Siles' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Hernando Siles', 'Venta y Media', v_zona_id, -18.294269, -66.859506, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Venta y Media', lat = -18.294269, lon = -66.859506, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Mariscal Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Mariscal Sucre', 'Coripata', v_zona_id, -18.37954, -66.82631, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Coripata', lat = -18.37954, lon = -66.82631, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Puñaca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Puñaca', 'Puñaca', v_zona_id, -18.406868, -67.015031, 'DISTRITO 101', '3')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Puñaca', lat = -18.406868, lon = -67.015031, distrito = 'DISTRITO 101', circunscripcion = '3' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Libertador Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Libertador Simon Bolivar', 'Cayumalliri', v_zona_id, -18.248551, -66.928394, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cayumalliri', lat = -18.248551, lon = -66.928394, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. German Busch', 'Catavi', v_zona_id, -18.496569, -66.960207, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Catavi', lat = -18.496569, lon = -66.960207, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Poopó' || '%' 
       OR 'Poopó' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Poopó', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4730' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4730', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Simón Bolívar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Simón Bolívar', 'Comunidad Central Callipampa', v_zona_id, -18.453366, -66.975778, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Central Callipampa', lat = -18.453366, lon = -66.975778, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pazña' || '%' 
       OR 'Pazña' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pazña', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4735' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4735', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Oscar Unzaga De La Vega' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Oscar Unzaga De La Vega', 'Pazña', v_zona_id, -18.59495, -66.9222, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pazña', lat = -18.59495, lon = -66.9222, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pazña' || '%' 
       OR 'Pazña' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pazña', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4733' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4733', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Rafael Pabon' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Rafael Pabon', 'Urmiri', v_zona_id, -18.578061, -66.876865, 'DISTRITO 104', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urmiri', lat = -18.578061, lon = -66.876865, distrito = 'DISTRITO 104', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pazña' || '%' 
       OR 'Pazña' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pazña', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4732' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4732', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Mariscal Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Mariscal Sucre', 'Peñas', v_zona_id, -18.69305, -66.75761, 'DISTRITO 105', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Peñas', lat = -18.69305, lon = -66.75761, distrito = 'DISTRITO 105', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pazña' || '%' 
       OR 'Pazña' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pazña', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4731' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4731', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Juan Lechin Oquendo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Juan Lechin Oquendo', 'Totoral', v_zona_id, -18.49693, -66.87602, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Totoral', lat = -18.49693, lon = -66.87602, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pazña' || '%' 
       OR 'Pazña' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pazña', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4734' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4734', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Guillermo Gutierrez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Guillermo Gutierrez', 'Avicaya', v_zona_id, -18.52423, -66.88187, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Avicaya', lat = -18.52423, lon = -66.88187, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Antequera' || '%' 
       OR 'Antequera' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Antequera', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4737' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4737', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Sebastian Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Sebastian Pagador', 'Antequera', v_zona_id, -18.478502, -66.842682, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Antequera', lat = -18.478502, lon = -66.842682, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Antequera' || '%' 
       OR 'Antequera' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Antequera', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4738' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4738', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Mariscal Antonio Jose De Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Mariscal Antonio Jose De Sucre', 'Chalguamayu', v_zona_id, -18.609782, -66.758004, 'DISTRITO 6', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chalguamayu', lat = -18.609782, lon = -66.758004, distrito = 'DISTRITO 6', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Antequera' || '%' 
       OR 'Antequera' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Antequera', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4741' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4741', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. 25 de Julio' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. 25 de Julio', 'Tutuni', v_zona_id, -18.579769, -66.737851, 'DISTRITO 4', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tutuni', lat = -18.579769, lon = -66.737851, distrito = 'DISTRITO 4', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Antequera' || '%' 
       OR 'Antequera' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Antequera', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4736' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4736', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Franz Tamayo', 'Iruma Vinto', v_zona_id, -18.481083, -66.782364, 'DISTRITO 3', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Iruma Vinto', lat = -18.481083, lon = -66.782364, distrito = 'DISTRITO 3', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Antequera' || '%' 
       OR 'Antequera' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Antequera', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4741' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4741', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Ticaña', v_zona_id, -18.531388, -66.775782, 'DISTRITO 4', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ticaña', lat = -18.531388, lon = -66.775782, distrito = 'DISTRITO 4', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Eduardo Avaroa', 'Huanuni', v_zona_id, -18.28687, -66.83648, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huanuni', lat = -18.28687, lon = -66.83648, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 18)
        FOR i IN 1..18 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Ayacucho' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Ayacucho', 'Huanuni', v_zona_id, -18.285718, -66.841304, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huanuni', lat = -18.285718, lon = -66.841304, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 15)
        FOR i IN 1..15 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Franz Tamayo', 'Huanuni', v_zona_id, -18.28328, -66.84327, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huanuni', lat = -18.28328, lon = -66.84327, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 13)
        FOR i IN 1..13 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Venezuela' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Venezuela', 'Huanuni', v_zona_id, -18.285898, -66.84446, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huanuni', lat = -18.285898, lon = -66.84446, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. 12 de Abril' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. 12 de Abril', 'Huanuni', v_zona_id, -18.28987, -66.83877, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huanuni', lat = -18.28987, lon = -66.83877, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4743' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4743', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Daniel Sanchez Bustamante' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Daniel Sanchez Bustamante', 'Cataricagua', v_zona_id, -18.27406, -66.81483, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cataricagua', lat = -18.27406, lon = -66.81483, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4746' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4746', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Victor Manuel Ayllon' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Victor Manuel Ayllon', 'Morococala', v_zona_id, -18.15128, -66.79549, 'DISTRITO 104', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Morococala', lat = -18.15128, lon = -66.79549, distrito = 'DISTRITO 104', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4746' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4746', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Oscar Alfaro' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Oscar Alfaro', 'Negro Pabellón', v_zona_id, -18.07138, -66.84819, 'DISTRITO 104', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Negro Pabellón', lat = -18.07138, lon = -66.84819, distrito = 'DISTRITO 104', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4745' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4745', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Huallatiri' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Huallatiri', 'Huallatiri', v_zona_id, -18.26101, -66.57692, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huallatiri', lat = -18.26101, lon = -66.57692, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Bombo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Bombo', 'Bombo', v_zona_id, -18.368409, -66.748663, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Bombo', lat = -18.368409, lon = -66.748663, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Tayaquira' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Tayaquira', 'Tayaquira', v_zona_id, -18.28287, -66.680746, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tayaquira', lat = -18.28287, lon = -66.680746, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Mariscal Sucre De Tarucamarca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Mariscal Sucre De Tarucamarca', 'Tarucamarca', v_zona_id, -18.274231, -66.747481, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tarucamarca', lat = -18.274231, lon = -66.747481, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Huanuni' || '%' 
       OR 'Huanuni' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Huanuni', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4744' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4744', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Gualberto Villarroel', 'Plaza Principal Viluyo', v_zona_id, -18.242717, -66.883943, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Plaza Principal Viluyo', lat = -18.242717, lon = -66.883943, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Machacamarca' || '%' 
       OR 'Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4747' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4747', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. P. D. Murillo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. P. D. Murillo', 'Machacamarca', v_zona_id, -18.172323, -67.022431, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Machacamarca', lat = -18.172323, lon = -67.022431, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 9)
        FOR i IN 1..9 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Machacamarca' || '%' 
       OR 'Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4748' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4748', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. German Busch', 'Sora Sora', v_zona_id, -18.16933, -66.96426, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sora Sora', lat = -18.16933, lon = -66.96426, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Machacamarca' || '%' 
       OR 'Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4748' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4748', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Adolfo Mier' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Adolfo Mier', 'Comunidad Sora', v_zona_id, -18.10496, -67.00506, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Sora', lat = -18.10496, lon = -67.00506, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Machacamarca' || '%' 
       OR 'Machacamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Machacamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4748' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4748', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Aco Aco Florida' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Aco Aco Florida', 'Comunidad Aco Aco sin calle sin numero', v_zona_id, -18.203933, -66.920821, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Aco Aco sin calle sin numero', lat = -18.203933, lon = -66.920821, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4750' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4750', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Franz Tamayo', 'Salinas de Garci Mendoza', v_zona_id, -19.636881, -67.670419, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Salinas de Garci Mendoza', lat = -19.636881, lon = -67.670419, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4749' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4749', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Central Puqui' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Central Puqui', 'Puqui', v_zona_id, -19.574162, -67.372138, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Puqui', lat = -19.574162, lon = -67.372138, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4750' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4750', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Ildefonso Murguia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Ildefonso Murguia', 'Inexa', v_zona_id, -19.71554, -67.947913, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Inexa', lat = -19.71554, lon = -67.947913, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4755' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4755', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Challacota' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Challacota', 'Challacota', v_zona_id, -19.254991, -67.758799, 'DISTRITO 108', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challacota', lat = -19.254991, lon = -67.758799, distrito = 'DISTRITO 108', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4756' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4756', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. German Busch', 'Jirira', v_zona_id, -19.857068, -67.572607, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Jirira', lat = -19.857068, lon = -67.572607, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4751' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4751', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Aroma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Aroma', 'Aroma', v_zona_id, -19.319523, -67.312972, 'DISTRITO 105', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Aroma', lat = -19.319523, lon = -67.312972, distrito = 'DISTRITO 105', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4754' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4754', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Otto Saucedo Rivera' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Otto Saucedo Rivera', 'Ucumasi', v_zona_id, -19.13243, -67.42606, 'DISTRITO 106', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ucumasi', lat = -19.13243, lon = -67.42606, distrito = 'DISTRITO 106', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4752' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4752', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Concepcion De Belen' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Concepcion De Belen', 'Concepción de Belén', v_zona_id, -19.194507, -67.878251, 'DISTRITO 109', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Concepción de Belén', lat = -19.194507, lon = -67.878251, distrito = 'DISTRITO 109', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4753' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4753', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. America San Martin' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. America San Martin', 'San Martín', v_zona_id, -19.275226, -67.599405, 'DISTRITO 107', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Martín', lat = -19.275226, lon = -67.599405, distrito = 'DISTRITO 107', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4749' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4749', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Villa Esperanza' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Villa Esperanza', 'Villa Esperanza', v_zona_id, -19.396214, -67.282974, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Esperanza', lat = -19.396214, lon = -67.282974, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4750' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4750', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Bolivia Luca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Bolivia Luca', 'Luca', v_zona_id, -19.589986, -67.899259, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Luca', lat = -19.589986, lon = -67.899259, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4749' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4749', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Challuma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Challuma', 'Localidad Challuma', v_zona_id, -19.595329, -67.315112, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Localidad Challuma', lat = -19.595329, lon = -67.315112, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC de Salinas' || '%' 
       OR 'AIOC de Salinas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC de Salinas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4749' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4749', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Bautista Saavedra de Tambillo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Bautista Saavedra de Tambillo', 'Tambo - Tambillo', v_zona_id, -19.430793, -67.351803, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tambo - Tambillo', lat = -19.430793, lon = -67.351803, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pampa Aullagas' || '%' 
       OR 'Pampa Aullagas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pampa Aullagas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4757' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4757', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Maria Sanchez Fernandez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Maria Sanchez Fernandez', 'Pampa Aullagas', v_zona_id, -19.195773, -67.060186, 'DISTRITO 1', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pampa Aullagas', lat = -19.195773, lon = -67.060186, distrito = 'DISTRITO 1', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pampa Aullagas' || '%' 
       OR 'Pampa Aullagas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pampa Aullagas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4759' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4759', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Gualberto Villarroel', 'Bengal Vinto', v_zona_id, -19.28341, -67.063199, 'DISTRITO 3', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Bengal Vinto', lat = -19.28341, lon = -67.063199, distrito = 'DISTRITO 3', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Pampa Aullagas' || '%' 
       OR 'Pampa Aullagas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Pampa Aullagas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4758' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4758', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Franz Tamayo', 'Ichalula', v_zona_id, -19.404759, -67.146793, 'DISTRITO 4', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ichalula', lat = -19.404759, lon = -67.146793, distrito = 'DISTRITO 4', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4766' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4766', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jose Maria Egues Cuellar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jose Maria Egues Cuellar', 'Sabaya', v_zona_id, -19.01429, -68.37302, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sabaya', lat = -19.01429, lon = -68.37302, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4771' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4771', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Sebastian  Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Sebastian  Pagador', 'Pacariza', v_zona_id, -18.958151, -68.424084, 'DISTRITO 108', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pacariza', lat = -18.958151, lon = -68.424084, distrito = 'DISTRITO 108', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4777' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4777', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Libertador Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Libertador Simon Bolivar', 'Pisiga Bolivar-Sucre', v_zona_id, -19.272222, -68.612822, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pisiga Bolivar-Sucre', lat = -19.272222, lon = -68.612822, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4774' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4774', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Ildefonso Murguia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Ildefonso Murguia', 'Julo', v_zona_id, -18.699872, -68.890921, 'DISTRITO 117', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Julo', lat = -18.699872, lon = -68.890921, distrito = 'DISTRITO 117', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4772' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4772', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. German Busch', 'Negrillos', v_zona_id, -18.827277, -68.611679, 'DISTRITO 114', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Negrillos', lat = -18.827277, lon = -68.611679, distrito = 'DISTRITO 114', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4768' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4768', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Eduardo Avaroa', 'Parajaya', v_zona_id, -19.049888, -68.863845, 'DISTRITO 116', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Parajaya', lat = -19.049888, lon = -68.863845, distrito = 'DISTRITO 116', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4775' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4775', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jose Merida Montaño' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jose Merida Montaño', 'Bella Vista', v_zona_id, -18.704061, -68.645687, 'DISTRITO 112', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Bella Vista', lat = -18.704061, lon = -68.645687, distrito = 'DISTRITO 112', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4775' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4775', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Miraflores', v_zona_id, -18.650745, -68.540517, 'DISTRITO 112', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Miraflores', lat = -18.650745, lon = -68.540517, distrito = 'DISTRITO 112', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4776' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4776', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Gualberto Villarroel', 'Sacabaya', v_zona_id, -18.573018, -68.788524, 'DISTRITO 118', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sacabaya', lat = -18.573018, lon = -68.788524, distrito = 'DISTRITO 118', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4778' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4778', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Villa Vitalina' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Villa Vitalina', 'Villa Vitalina', v_zona_id, -19.191536, -68.355602, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Vitalina', lat = -19.191536, lon = -68.355602, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4762' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4762', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Pitacollo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Pitacollo', 'San Antonio de Pitacollo', v_zona_id, -19.053071, -68.590276, 'DISTRITO 107', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Antonio de Pitacollo', lat = -19.053071, lon = -68.590276, distrito = 'DISTRITO 107', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4773' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4773', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Jose Antonio Arce' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Jose Antonio Arce', 'Quea Queani', v_zona_id, -18.746911, -68.63883, 'DISTRITO 113', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Quea Queani', lat = -18.746911, lon = -68.63883, distrito = 'DISTRITO 113', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4770' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4770', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Tunapa', v_zona_id, -18.865578, -68.521926, 'DISTRITO 111', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tunapa', lat = -18.865578, lon = -68.521926, distrito = 'DISTRITO 111', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4765' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4765', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Felix Fernandez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Felix Fernandez', 'Cruz de Huayllas', v_zona_id, -18.966828, -68.52041, 'DISTRITO 109', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cruz de Huayllas', lat = -18.966828, lon = -68.52041, distrito = 'DISTRITO 109', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4763' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4763', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Maria Evans Cuellar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Maria Evans Cuellar', 'Villa Rosario', v_zona_id, -19.093213, -68.342912, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Rosario', lat = -19.093213, lon = -68.342912, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4769' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4769', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Pedro Domingo Murillo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Pedro Domingo Murillo', 'Alaroco', v_zona_id, -18.923541, -68.538342, 'DISTRITO 110', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Alaroco', lat = -18.923541, lon = -68.538342, distrito = 'DISTRITO 110', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4761' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4761', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Veralines' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Veralines', 'Pagador', v_zona_id, -19.203369, -68.55409, 'DISTRITO 105', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Pagador', lat = -19.203369, lon = -68.55409, distrito = 'DISTRITO 105', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4764' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4764', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Cahuana' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Cahuana', 'Cahuana', v_zona_id, -19.062485, -68.500844, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cahuana', lat = -19.062485, lon = -68.500844, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4769' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4769', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jose Maria Montaño' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jose Maria Montaño', 'Chulumani', v_zona_id, -18.903093, -68.532549, 'DISTRITO 110', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chulumani', lat = -18.903093, lon = -68.532549, distrito = 'DISTRITO 110', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4775' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4775', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Japon', v_zona_id, -18.73893, -68.513404, 'DISTRITO 112', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Japon', lat = -18.73893, lon = -68.513404, distrito = 'DISTRITO 112', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4772' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4772', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Franz Tamayo', 'Villa Tunari', v_zona_id, -18.790483, -68.610606, 'DISTRITO 114', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Tunari', lat = -18.790483, lon = -68.610606, distrito = 'DISTRITO 114', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4772' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4772', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal de Pacocahua' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal de Pacocahua', 'San José de Pacocahua', v_zona_id, -18.791549, -68.807868, 'DISTRITO 114', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San José de Pacocahua', lat = -18.791549, lon = -68.807868, distrito = 'DISTRITO 114', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4764' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4764', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Agua Rica', v_zona_id, -19.004573, -68.474204, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Agua Rica', lat = -19.004573, lon = -68.474204, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4778' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4778', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E.  Concepcion Comujo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E.  Concepcion Comujo', 'Concepción Comujo', v_zona_id, -19.210222, -68.389138, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Concepción Comujo', lat = -19.210222, lon = -68.389138, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4763' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4763', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Localidad Nueva España Buen Retiro', v_zona_id, -19.115968, -68.330178, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Localidad Nueva España Buen Retiro', lat = -19.115968, lon = -68.330178, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Sabaya' || '%' 
       OR 'Sabaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Sabaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4766' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4766', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento de Huancalle' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento de Huancalle', 'Comunidad de Huancalle', v_zona_id, -19.031726, -68.388044, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad de Huancalle', lat = -19.031726, lon = -68.388044, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Coipasa' || '%' 
       OR 'Coipasa' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Coipasa', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4779' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4779', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Coipasa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Coipasa', 'Coipasa', v_zona_id, -19.276223, -68.27834, 'DISTRITO 1', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Coipasa', lat = -19.276223, lon = -68.27834, distrito = 'DISTRITO 1', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC Uru Chipaya' || '%' 
       OR 'AIOC Uru Chipaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC Uru Chipaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4782' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4782', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Santa Ana' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Santa Ana', 'Chipaya', v_zona_id, -19.041395, -68.0896, 'DISTRITO 1', '3')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chipaya', lat = -19.041395, lon = -68.0896, distrito = 'DISTRITO 1', circunscripcion = '3' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC Uru Chipaya' || '%' 
       OR 'AIOC Uru Chipaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC Uru Chipaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4783' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4783', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Puente Topater' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Puente Topater', 'Ayparavi', v_zona_id, -19.032593, -67.913977, 'DISTRITO 3', '3')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Ayparavi', lat = -19.032593, lon = -67.913977, distrito = 'DISTRITO 3', circunscripcion = '3' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'AIOC Uru Chipaya' || '%' 
       OR 'AIOC Uru Chipaya' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('AIOC Uru Chipaya', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4784' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4784', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal de Vestrullani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal de Vestrullani', 'Vestrullani', v_zona_id, -19.075304, -68.081231, 'DISTRITO 2', '3')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Vestrullani', lat = -19.075304, lon = -68.081231, distrito = 'DISTRITO 2', circunscripcion = '3' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4788' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4788', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nacional Toledo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nacional Toledo', 'Toledo', v_zona_id, -18.1808, -67.4108, 'DISTRITO 2', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Toledo', lat = -18.1808, lon = -67.4108, distrito = 'DISTRITO 2', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4794' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4794', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Corregimiento Alto Saucari' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Corregimiento Alto Saucari', 'Alto Saucari', v_zona_id, -18.156276, -67.638174, 'DISTRITO 6', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Alto Saucari', lat = -18.156276, lon = -67.638174, distrito = 'DISTRITO 6', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4796' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4796', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. M. M. Vaca Guzman' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. M. M. Vaca Guzman', 'Chuquiña', v_zona_id, -17.803102, -67.469823, 'DISTRITO 5', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chuquiña', lat = -17.803102, lon = -67.469823, distrito = 'DISTRITO 5', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4795' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4795', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Isac Porto Carrera' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Isac Porto Carrera', 'Challavito', v_zona_id, -18.02908, -67.596603, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challavito', lat = -18.02908, lon = -67.596603, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4786' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4786', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. German Busch 1' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. German Busch 1', 'Culluri', v_zona_id, -18.26623, -67.54126, 'DISTRITO 7', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Culluri', lat = -18.26623, lon = -67.54126, distrito = 'DISTRITO 7', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4785' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4785', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Antonio Jose De Sucre' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Antonio Jose De Sucre', 'Chocarasi', v_zona_id, -18.37418, -67.51073, 'DISTRITO 8', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chocarasi', lat = -18.37418, lon = -67.51073, distrito = 'DISTRITO 8', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4792' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4792', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Otto Saucedo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Otto Saucedo', 'Catuyo', v_zona_id, -18.48854, -67.5033, 'DISTRITO 9', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Catuyo', lat = -18.48854, lon = -67.5033, distrito = 'DISTRITO 9', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4790' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4790', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Pumasara' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Pumasara', 'Untavi', v_zona_id, -18.6561, -67.35503, 'DISTRITO 12', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Untavi', lat = -18.6561, lon = -67.35503, distrito = 'DISTRITO 12', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4793' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4793', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Elizardo Perez 1' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Elizardo Perez 1', 'Cari Cari', v_zona_id, -18.29798, -67.28907, 'DISTRITO 10', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cari Cari', lat = -18.29798, lon = -67.28907, distrito = 'DISTRITO 10', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4791' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4791', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. German Busch II' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. German Busch II', 'Challa Cruz', v_zona_id, -18.50244, -67.40559, 'DISTRITO 11', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Challa Cruz', lat = -18.50244, lon = -67.40559, distrito = 'DISTRITO 11', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4794' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4794', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Eduardo Avaroa', 'Collpa Huma', v_zona_id, -18.20436, -67.58844, 'DISTRITO 6', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Collpa Huma', lat = -18.20436, lon = -67.58844, distrito = 'DISTRITO 6', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4792' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4792', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Bartolina Sisa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Bartolina Sisa', 'Sica Ullami', v_zona_id, -18.43586, -67.46616, 'DISTRITO 9', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sica Ullami', lat = -18.43586, lon = -67.46616, distrito = 'DISTRITO 9', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4794' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4794', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Franz Tamayo', 'Kulluri', v_zona_id, -18.1406, -67.59203, 'DISTRITO 6', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Kulluri', lat = -18.1406, lon = -67.59203, distrito = 'DISTRITO 6', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4792' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4792', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Marcelo Quiroga Santa Cruz' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Marcelo Quiroga Santa Cruz', 'Central Jauso', v_zona_id, -18.391827, -67.404706, 'DISTRITO 9', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Jauso', lat = -18.391827, lon = -67.404706, distrito = 'DISTRITO 9', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4796' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4796', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Gualberto Villarroel', 'Toma Toma', v_zona_id, -17.945202, -67.494946, 'DISTRITO 5', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Toma Toma', lat = -17.945202, lon = -67.494946, distrito = 'DISTRITO 5', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4795' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4795', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Leoncio Mier Ávila' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Leoncio Mier Ávila', 'Tijllacahua', v_zona_id, -18.098629, -67.617264, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tijllacahua', lat = -18.098629, lon = -67.617264, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4795' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4795', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Villa Cruce', v_zona_id, -17.97688, -67.569353, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Cruce', lat = -17.97688, lon = -67.569353, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4795' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4795', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Tres Cruces' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Tres Cruces', 'Localidad de Tres Cruces', v_zona_id, -18.02492, -67.377143, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Localidad de Tres Cruces', lat = -18.02492, lon = -67.377143, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4792' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4792', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal Central Molloco' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal Central Molloco', 'Central Molloco', v_zona_id, -18.403781, -67.491011, 'DISTRITO 9', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Central Molloco', lat = -18.403781, lon = -67.491011, distrito = 'DISTRITO 9', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4792' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4792', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal Jacha Ullami' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal Jacha Ullami', 'Jacha Ullani', v_zona_id, -18.443163, -67.434095, 'DISTRITO 9', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Jacha Ullani', lat = -18.443163, lon = -67.434095, distrito = 'DISTRITO 9', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Toledo' || '%' 
       OR 'Toledo' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Toledo', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4793' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4793', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal', 'Machacamarca', v_zona_id, -18.384752, -67.320841, 'DISTRITO 10', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Machacamarca', lat = -18.384752, lon = -67.320841, distrito = 'DISTRITO 10', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Benedeto Vincenti' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Benedeto Vincenti', 'Eucaliptus', v_zona_id, -17.594135, -67.509556, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Eucaliptus', lat = -17.594135, lon = -67.509556, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Metodista Calama (Tarucamarca)' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Metodista Calama (Tarucamarca)', 'Av. Cochabamba', v_zona_id, -17.598676, -67.513797, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Av. Cochabamba', lat = -17.598676, lon = -67.513797, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Amachuma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Amachuma', 'Amachuma', v_zona_id, -17.62614, -67.39827, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Amachuma', lat = -17.62614, lon = -67.39827, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Alcamarca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Alcamarca', 'Plaza central de Alcamarca', v_zona_id, -17.5953, -67.45214, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Plaza central de Alcamarca', lat = -17.5953, lon = -67.45214, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Huancaroma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Huancaroma', 'Huancaroma', v_zona_id, -17.663138, -67.490722, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huancaroma', lat = -17.663138, lon = -67.490722, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Quelcata' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Quelcata', 'Quelcata', v_zona_id, -17.561034, -67.485767, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Quelcata', lat = -17.561034, lon = -67.485767, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Eucaliptus' || '%' 
       OR 'Eucaliptus' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Eucaliptus', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4797' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4797', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Machacamarca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Machacamarca', 'Machacamarca', v_zona_id, -17.642346, -67.3585, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Machacamarca', lat = -17.642346, lon = -67.3585, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Andamarca' || '%' 
       OR 'Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4800' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4800', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Sebastian Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Sebastian Pagador', 'Marka Andamarca', v_zona_id, -18.779792, -67.50735, 'DISTRITO 1', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Marka Andamarca', lat = -18.779792, lon = -67.50735, distrito = 'DISTRITO 1', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Andamarca' || '%' 
       OR 'Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4798' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4798', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Orinoca' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Orinoca', 'Orinoca', v_zona_id, -18.966748, -67.256662, 'DISTRITO 4', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Orinoca', lat = -18.966748, lon = -67.256662, distrito = 'DISTRITO 4', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 4)
        FOR i IN 1..4 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Andamarca' || '%' 
       OR 'Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4799' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4799', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Mejillones' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Mejillones', 'Eduardo Avaroa Marka', v_zona_id, -18.870305, -67.500191, 'DISTRITO 3', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Eduardo Avaroa Marka', lat = -18.870305, lon = -67.500191, distrito = 'DISTRITO 3', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Belén de Andamarca' || '%' 
       OR 'Belén de Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Belén de Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4802' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4802', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Tec. Humanistico Simon Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Tec. Humanistico Simon Bolivar', 'Belén de Andamarca', v_zona_id, -18.815636, -67.637224, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Belén de Andamarca', lat = -18.815636, lon = -67.637224, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Belén de Andamarca' || '%' 
       OR 'Belén de Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Belén de Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4803' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4803', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Elizardo Perez' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Elizardo Perez', 'Calama', v_zona_id, -18.76107, -67.67679, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calama', lat = -18.76107, lon = -67.67679, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Belén de Andamarca' || '%' 
       OR 'Belén de Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Belén de Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4804' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4804', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Bolivia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Bolivia', 'Real Machacamarca', v_zona_id, -18.75119, -67.688811, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Real Machacamarca', lat = -18.75119, lon = -67.688811, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Belén de Andamarca' || '%' 
       OR 'Belén de Andamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Belén de Andamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4803' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4803', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Aniceto Arce' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Aniceto Arce', 'Cruz de Huayllamarca', v_zona_id, -18.740272, -67.757298, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Cruz de Huayllamarca', lat = -18.740272, lon = -67.757298, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4811' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4811', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Totora' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Totora', 'Totora', v_zona_id, -17.792046, -68.145564, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Totora', lat = -17.792046, lon = -68.145564, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 5)
        FOR i IN 1..5 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4808' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4808', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Franz Tamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Franz Tamayo', 'Huacanapi', v_zona_id, -17.86177, -68.03925, 'DISTRITO 105', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Huacanapi', lat = -17.86177, lon = -68.03925, distrito = 'DISTRITO 105', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4807' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4807', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Marquirivi' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Marquirivi', 'Marquirivi', v_zona_id, -17.954811, -67.97402, 'DISTRITO 107', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Marquirivi', lat = -17.954811, lon = -67.97402, distrito = 'DISTRITO 107', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4809' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4809', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Romerocota' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Romerocota', 'Romerocota', v_zona_id, -17.920195, -68.25571, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Romerocota', lat = -17.920195, lon = -68.25571, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4810' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4810', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Sebastian Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Sebastian Pagador', 'Crucero', v_zona_id, -17.791346, -68.285566, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Crucero', lat = -17.791346, lon = -68.285566, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4805' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4805', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Nal. Calazaya' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Nal. Calazaya', 'Calazaya', v_zona_id, -17.660745, -68.297235, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calazaya', lat = -17.660745, lon = -68.297235, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4806' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4806', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Litoral De Culta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Litoral De Culta', 'Culta', v_zona_id, -17.97308, -68.038518, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Culta', lat = -17.97308, lon = -68.038518, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4809' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4809', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Vino Huta' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Vino Huta', 'Vino Huta', v_zona_id, -17.850172, -68.233696, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Vino Huta', lat = -17.850172, lon = -68.233696, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4808' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4808', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Central Sora Sora' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Central Sora Sora', 'Sora Sora', v_zona_id, -17.935361, -68.105903, 'DISTRITO 105', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Sora Sora', lat = -17.935361, lon = -68.105903, distrito = 'DISTRITO 105', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4809' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4809', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Villa Irpoco' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Villa Irpoco', 'Villa Irpoco', v_zona_id, -17.874679, -68.330077, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Irpoco', lat = -17.874679, lon = -68.330077, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Totora' || '%' 
       OR 'Totora' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Totora', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4807' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4807', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Centro Revito' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Centro Revito', 'Centro Revito', v_zona_id, -17.910333, -68.022179, 'DISTRITO 107', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Centro Revito', lat = -17.910333, lon = -68.022179, distrito = 'DISTRITO 107', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4821' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4821', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E.  Gualberto Villarroel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E.  Gualberto Villarroel', 'Santiago de Huari', v_zona_id, -19.016533, -66.772783, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Santiago de Huari', lat = -19.016533, lon = -66.772783, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 7)
        FOR i IN 1..7 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4821' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4821', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. San Pedro de Condo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. San Pedro de Condo', 'Condo C(C.San Pedro de Condo)', v_zona_id, -19.043057, -66.747213, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Condo C(C.San Pedro de Condo)', lat = -19.043057, lon = -66.747213, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4820' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4820', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Sala Comunal de Condo K' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Sala Comunal de Condo K', 'Condo K', v_zona_id, -19.157834, -66.776642, 'DISTRITO 102', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Condo K', lat = -19.157834, lon = -66.776642, distrito = 'DISTRITO 102', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4813' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4813', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Urmiri De Quillacas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Urmiri De Quillacas', 'Urmiri', v_zona_id, -19.22725, -66.720456, 'DISTRITO 108', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Urmiri', lat = -19.22725, lon = -66.720456, distrito = 'DISTRITO 108', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4814' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4814', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Vichaj Lupe' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Vichaj Lupe', 'Vichaj Lupe', v_zona_id, -19.254681, -66.752658, 'DISTRITO 106', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Vichaj Lupe', lat = -19.254681, lon = -66.752658, distrito = 'DISTRITO 106', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4817' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4817', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Nucleo Marca Lagunillas' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Nucleo Marca Lagunillas', 'Lagunillas', v_zona_id, -19.230337, -66.273281, 'DISTRITO 110', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Lagunillas', lat = -19.230337, lon = -66.273281, distrito = 'DISTRITO 110', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4819' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4819', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Nucleo Escolar Bolivia' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Nucleo Escolar Bolivia', 'Guadalupe', v_zona_id, -19.151814, -66.744438, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Guadalupe', lat = -19.151814, lon = -66.744438, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4816' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4816', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Caico Bolivar' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Caico Bolivar', 'Caico Bolivar', v_zona_id, -19.189137, -66.758494, 'DISTRITO 105', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Caico Bolivar', lat = -19.189137, lon = -66.758494, distrito = 'DISTRITO 105', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4818' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4818', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Castilla Huma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Castilla Huma', 'Castilla Huma', v_zona_id, -19.139969, -66.713428, 'DISTRITO 104', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Castilla Huma', lat = -19.139969, lon = -66.713428, distrito = 'DISTRITO 104', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4821' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4821', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Calacota' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Calacota', 'Calacota', v_zona_id, -19.141719, -66.466079, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Calacota', lat = -19.141719, lon = -66.466079, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4821' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4821', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Llapallapani' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Llapallapani', 'Uru Uru Llapa Llapani', v_zona_id, -19.010813, -66.81959, 'DISTRITO 101', '3')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Uru Uru Llapa Llapani', lat = -19.010813, lon = -66.81959, distrito = 'DISTRITO 101', circunscripcion = '3' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4821' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4821', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Villa Verde' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Villa Verde', 'Villa Verde', v_zona_id, -19.118479, -66.767525, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Verde', lat = -19.118479, lon = -66.767525, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4815' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4815', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Lucumpaya' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Lucumpaya', 'Lucumpaya', v_zona_id, -19.292601, -66.751494, 'DISTRITO 107', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Lucumpaya', lat = -19.292601, lon = -66.751494, distrito = 'DISTRITO 107', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4821' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4821', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Nazacara' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Nazacara', 'Villa Nazacara', v_zona_id, -19.179889, -66.493514, 'DISTRITO 101', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Villa Nazacara', lat = -19.179889, lon = -66.493514, distrito = 'DISTRITO 101', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4812' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4812', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Challamayo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Challamayo', 'Belen de Challamayo', v_zona_id, -19.225019, -66.396129, 'DISTRITO 109', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Belen de Challamayo', lat = -19.225019, lon = -66.396129, distrito = 'DISTRITO 109', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huari' || '%' 
       OR 'Santiago de Huari' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huari', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4819' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4819', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Sede Social' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Sede Social', 'Comunidad Iscacollo', v_zona_id, -19.141611, -66.759512, 'DISTRITO 103', '31')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Comunidad Iscacollo', lat = -19.141611, lon = -66.759512, distrito = 'DISTRITO 103', circunscripcion = '31' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'La Rivera' || '%' 
       OR 'La Rivera' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('La Rivera', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4822' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4822', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. La Rivera' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. La Rivera', 'La Rivera', v_zona_id, -19.0056, -68.63965, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'La Rivera', lat = -19.0056, lon = -68.63965, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Todos Santos' || '%' 
       OR 'Todos Santos' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Todos Santos', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4823' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4823', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Eduardo Avaroa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Eduardo Avaroa', 'Todos Santos', v_zona_id, -19.015235, -68.719573, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Todos Santos', lat = -19.015235, lon = -68.719573, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Carangas' || '%' 
       OR 'Carangas' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Carangas', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4824' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4824', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Eliodoro Villazon' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Eliodoro Villazon', 'Carangas', v_zona_id, -18.93954, -68.62348, 'DISTRITO 1', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Carangas', lat = -18.93954, lon = -68.62348, distrito = 'DISTRITO 1', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4832' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4832', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. José Mérida Montaño' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. José Mérida Montaño', 'Plaza Huari Jipiña', v_zona_id, -17.834926, -67.943044, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Plaza Huari Jipiña', lat = -17.834926, lon = -67.943044, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 3)
        FOR i IN 1..3 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4832' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4832', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. Mejillones' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. Mejillones', 'Romero Huma', v_zona_id, -17.864482, -67.910706, 'DISTRITO 101', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Romero Huma', lat = -17.864482, lon = -67.910706, distrito = 'DISTRITO 101', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4826' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4826', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Pedro Domingo Murillo' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Pedro Domingo Murillo', 'Chuquichambi', v_zona_id, -17.910032, -67.809175, 'DISTRITO 106', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chuquichambi', lat = -17.910032, lon = -67.809175, distrito = 'DISTRITO 106', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4829' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4829', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U. E. San Miguel' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U. E. San Miguel', 'San Miguel', v_zona_id, -17.958219, -67.748952, 'DISTRITO 107', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'San Miguel', lat = -17.958219, lon = -67.748952, distrito = 'DISTRITO 107', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4830' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4830', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Llanquera' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Llanquera', 'Llanquera Marka', v_zona_id, -17.988524, -67.692189, 'DISTRITO 108', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Llanquera Marka', lat = -17.988524, lon = -67.692189, distrito = 'DISTRITO 108', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 2)
        FOR i IN 1..2 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4828' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4828', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'U.E. Sebastian Pagador' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('U.E. Sebastian Pagador', 'Belén de Choquecota', v_zona_id, -17.998219, -67.850169, 'DISTRITO 105', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Belén de Choquecota', lat = -17.998219, lon = -67.850169, distrito = 'DISTRITO 105', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4831' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4831', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Tunupa' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Tunupa', 'Tunupa', v_zona_id, -17.808821, -67.885783, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Tunupa', lat = -17.808821, lon = -67.885783, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4827' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4827', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. German Busch' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. German Busch', 'Bella Vista Marka', v_zona_id, -18.054506, -67.637986, 'DISTRITO 109', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Bella Vista Marka', lat = -18.054506, lon = -67.637986, distrito = 'DISTRITO 109', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4834' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4834', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Col. Chojñohuma' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Col. Chojñohuma', 'Chojñohuma', v_zona_id, -17.755446, -67.999142, 'DISTRITO 103', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Chojñohuma', lat = -17.755446, lon = -67.999142, distrito = 'DISTRITO 103', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4833' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4833', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Esc. Jesus Belen' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Esc. Jesus Belen', 'Puerto Ñequeta', v_zona_id, -17.792283, -68.020418, 'DISTRITO 102', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Puerto Ñequeta', lat = -17.792283, lon = -68.020418, distrito = 'DISTRITO 102', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;

DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || 'Santiago de Huayllamarca' || '%' 
       OR 'Santiago de Huayllamarca' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('Santiago de Huayllamarca', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE 'Zona 4831' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('Zona 4831', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE 'Casa Comunal Mitma Marka' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('Casa Comunal Mitma Marka', 'Mitma Marka', v_zona_id, -17.846556, -67.881165, 'DISTRITO 104', '32')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = 'Mitma Marka', lat = -17.846556, lon = -67.881165, distrito = 'DISTRITO 104', circunscripcion = '32' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a 1)
        FOR i IN 1..1 LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;
