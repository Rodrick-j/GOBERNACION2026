const fs = require('fs');
const dotenv = require('dotenv');
const { createClient } = require('@supabase/supabase-js');

dotenv.config({ path: '.env.local' });
const supabase = createClient(process.env.NEXT_PUBLIC_SUPABASE_URL, process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);

const txt = fs.readFileSync('../supabase/migrations/08_importacion_kml_recintos.sql', 'utf8');
const munisKml = [...new Set([...txt.matchAll(/municipios WHERE nombre ILIKE '(.*?)' LIMIT 1/g)].map(m => m[1]))];

async function run() {
  const { data: dbMunis } = await supabase.from('municipios').select('nombre');
  const dbNames = dbMunis.map(d => d.nombre.toLowerCase());
  
  const notFound = munisKml.filter(m => !dbNames.includes(m.toLowerCase()));
  console.log('Municipios IN KML but NOT IN DB:');
  console.log(notFound);

  const { data: numRecintos } = await supabase.from('recintos').select('id, nombre');
  console.log('Total Recintos in DB:', numRecintos.length);

  const { data: missingCoords } = await supabase.from('recintos').select('id, nombre, lat, lon').or('lat.is.null,lon.is.null');
  console.log('Missing Coordinates:', missingCoords.length);

  const { data: missingZonas } = await supabase.from('recintos')
    .select(`id, nombre, zona_id`)
    .is('zona_id', null);
  console.log('Missing Zona ID:', missingZonas.length);
}
run();
