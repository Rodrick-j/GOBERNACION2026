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

async function dump() {
  const { data: recintos, error } = await supabase
    .from('recintos')
    .select('id, nombre, zonas(nombre, municipios(nombre, provincias(nombre)))')
    .order('nombre');

  if (error) {
    console.error(error);
    return;
  }

  const lines = recintos.map(r => `[${r.id}] ${r.nombre} | ${r.zonas?.municipios?.nombre} | ${r.zonas?.municipios?.provincias?.nombre}`);
  fs.writeFileSync(path.join(__dirname, 'dump_recintos.txt'), lines.join('\n'));
  console.log('Dump completed: dump_recintos.txt');
}

dump();
