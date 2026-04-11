import { createClient } from '@supabase/supabase-js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const envPath = path.join(__dirname, '.env.local');
const envContent = fs.readFileSync(envPath, 'utf8');

const getEnv = (key) => {
  const match = envContent.match(new RegExp(`${key}=(.*)`));
  return match ? match[1].trim() : null;
};

const supabaseUrl = getEnv('NEXT_PUBLIC_SUPABASE_URL');
const supabaseServiceKey = getEnv('SUPABASE_SERVICE_ROLE_KEY');

const supabase = createClient(supabaseUrl, supabaseServiceKey);

async function diagnose() {
  const { data: recintos, error } = await supabase
    .from('recintos')
    .select('id, nombre, zonas(id, nombre, municipios(id, nombre, provincias(id, nombre)))');

  if (error) {
    console.error(error);
    return;
  }

  console.log(`Total recintos: ${recintos.length}`);
  
  const stats = {};
  recintos.forEach(r => {
    const prov = r.zonas?.municipios?.provincias?.nombre || 'SIN PROVINCIA';
    const muni = r.zonas?.municipios?.nombre || 'SIN MUNICIPIO';
    const key = `${prov} - ${muni}`;
    stats[key] = (stats[key] || 0) + 1;
    if (prov !== 'CERCADO' || muni !== 'ORURO') {
        // console.log(`NON-CAPITAL: [${r.id}] ${r.nombre} | ${key}`);
    }
  });

  console.log('Distribución por Provincia - Municipio:');
  console.log(JSON.stringify(stats, null, 2));
}

diagnose();
