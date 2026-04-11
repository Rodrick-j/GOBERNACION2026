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

async function findToDelete() {
  const { data: recintos, error } = await supabase
    .from('recintos')
    .select('id, nombre')
    .order('id');

  if (error) {
    console.error(error);
    return;
  }

  // Los de la capital suelen ser IDs bajos (1-114 aprox)
  // Los a borrar suelen ser los 400+ o nombres genéricos
  const toDelete = recintos.filter(r => {
    const n = r.nombre.toUpperCase();
    return r.id >= 400 || n.includes('JEFE') || n.includes('MESA') || n.includes('ELECCIONES');
  });

  console.log(`TOTAL: ${recintos.length}`);
  console.log(`A BORRAR (${toDelete.length}):`);
  toDelete.forEach(r => console.log(`- [${r.id}] ${r.nombre}`));
}

findToDelete();
