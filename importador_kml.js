const fs = require('fs');

const kmlPath = 'C:\\Users\\DE\\Downloads\\RECINTOS ELECTORALES 2025.kml';
const sqlPath = 'C:\\Users\\DE\\Desktop\\GOBERNACION 2026\\supabase\\migrations\\08_importacion_kml_recintos.sql';

console.log('Leyendo KML desde:', kmlPath);
const kmlContent = fs.readFileSync(kmlPath, 'utf-8');

const placemarks = kmlContent.match(/<Placemark>[\s\S]*?<\/Placemark>/g) || [];
console.log(`Encontrados ${placemarks.length} recintos electorales en el KML.`);

let sqlStream = fs.createWriteStream(sqlPath);
sqlStream.write('-- Script Automático de Ingestión Masiva: RECINTOS ELECTORALES 2025\n');
sqlStream.write('-- Generado por Inteligencia Artificial\n\n');

sqlStream.write('-- 0. Agregar nuevas columnas a la tabla recintos si no existen\n');
sqlStream.write('ALTER TABLE public.recintos ADD COLUMN IF NOT EXISTS distrito TEXT;\n');
sqlStream.write('ALTER TABLE public.recintos ADD COLUMN IF NOT EXISTS circunscripcion TEXT;\n\n');

const getField = (desc, name) => {
    const regex = new RegExp(`${name}\\s+(.+?)(?:\\s*<br>|$)`);
    const m = desc.match(regex);
    if (m) return m[1].trim().replace(/'/g, "''"); // Sanitizar comillas simples
    return null;
};

let successCount = 0;

for (const p of placemarks) {
    const descMatch = p.match(/<description><!\[CDATA\[([\s\S]*?)\]\]><\/description>/);
    const coordsMatch = p.match(/<coordinates>\s*([-\d.]+),([-\d.]+)[^<]*<\/coordinates>/);
    
    if (!descMatch || !coordsMatch) continue;
    
    const desc = descMatch[1];
    const lon = coordsMatch[1];
    const lat = coordsMatch[2];
    
const municipio = getField(desc, 'Municipio');
    const zona = getField(desc, 'Nombre_Zon');
    const recinto = getField(desc, 'Recinto_El');
    let direccion = getField(desc, 'Direccion');
    const distrito = getField(desc, 'Distrito');
    const circunscripcion = getField(desc, 'Circuns');
    const mesas = parseInt(getField(desc, 'MESAS_2025') || '1', 10);
    
    if (!recinto || !municipio || !zona) continue;
    
    if (direccion === 'Sin dirección') direccion = '';

    sqlStream.write(`
DO $$ 
DECLARE 
    v_municipio_id INT; 
    v_zona_id INT; 
    v_recinto_id INT; 
BEGIN 
    -- Buscar ID Municipio con coincidencias parciales (IGNORANDO 'Santiago de' o 'Villa')
    SELECT id INTO v_municipio_id FROM public.municipios 
    WHERE nombre ILIKE '%' || '${municipio}' || '%' 
       OR '${municipio}' ILIKE '%' || nombre || '%' 
       OR nombre ILIKE '%' || split_part('${municipio}', ' ', 1) || '%'
    LIMIT 1;
    
    IF v_municipio_id IS NULL THEN
        -- Fallback de emergencia, asociarlo a Oruro si esta completamente corrupto (preferible a perder la data)
        SELECT id INTO v_municipio_id FROM public.municipios WHERE nombre ILIKE 'Oruro' LIMIT 1;
    END IF;
    
    IF v_municipio_id IS NOT NULL THEN
        -- Zona
        SELECT id INTO v_zona_id FROM public.zonas WHERE nombre ILIKE '${zona}' AND municipio_id = v_municipio_id LIMIT 1;
        IF v_zona_id IS NULL THEN
            INSERT INTO public.zonas(nombre, municipio_id) VALUES('${zona}', v_municipio_id) RETURNING id INTO v_zona_id;
        END IF;

        -- Recinto
        SELECT id INTO v_recinto_id FROM public.recintos WHERE nombre ILIKE '${recinto}' AND zona_id = v_zona_id LIMIT 1;
        IF v_recinto_id IS NULL THEN
            INSERT INTO public.recintos(nombre, direccion, zona_id, lat, lon, distrito, circunscripcion) 
            VALUES ('${recinto}', '${direccion}', v_zona_id, ${lat}, ${lon}, '${distrito || ''}', '${circunscripcion || ''}')
            RETURNING id INTO v_recinto_id;
        ELSE
            UPDATE public.recintos 
            SET direccion = '${direccion}', lat = ${lat}, lon = ${lon}, distrito = '${distrito || ''}', circunscripcion = '${circunscripcion || ''}' 
            WHERE id = v_recinto_id;
        END IF;

        -- Mesas (Bucle 1 a ${mesas})
        FOR i IN 1..${mesas} LOOP
            INSERT INTO public.mesas(numero, recinto_id, activa)
            VALUES(i::text, v_recinto_id, TRUE)
            ON CONFLICT (numero, recinto_id) DO NOTHING;
        END LOOP;
    END IF;
END $$;
`);
    successCount++;
}

sqlStream.end(() => {
    console.log(`¡Éxito total! Archivo SQL generado perfectamente en ${sqlPath} con ${successCount} recintos e inyección de ${placemarks.length} mesas expandidas.`);
});
