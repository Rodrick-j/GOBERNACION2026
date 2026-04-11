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

async function cleanup() {
  console.log('--- Limpiando datos de provincias (No Capital) ---');

  // 1. Identificar recintos a borrar (IDs >= 400 identificados como pruebas/rural)
  const { data: recintos, error: rError } = await supabase
    .from('recintos')
    .select('id, nombre')
    .gte('id', 400);

  if (rError) {
    console.error('Error al obtener recintos:', rError);
    return;
  }

  const idsToDelete = recintos.map(r => r.id);

  console.log(`Se identificaron ${recintos.length} recintos para borrar.`);
  recintos.forEach(r => console.log(`- [${r.id}] ${r.nombre}`));

  if (idsToDelete.length === 0) {
    console.log('No hay recintos que borrar.');
    return;
  }

  // 2. Borrar militantes asociados
  console.log('Borrando militantes asociados...');
  const { error: mError } = await supabase
    .from('militantes')
    .delete()
    .in('recinto_id', idsToDelete);
  
  if (mError) console.error('Error al borrar militantes:', mError);
  else console.log('Militantes borrados correctamente.');

  // 3. Borrar mesas asociadas
  console.log('Borrando mesas asociadas...');
  const { error: meError } = await supabase
    .from('mesas')
    .delete()
    .in('recinto_id', idsToDelete);

  if (meError) console.error('Error al borrar mesas:', meError);
  else console.log('Mesas borradas correctamente.');

  // 4. Borrar recintos
  console.log('Borrando recintos...');
  const { error: dError } = await supabase
    .from('recintos')
    .delete()
    .in('id', idsToDelete);

  if (dError) console.error('Error al borrar recintos:', dError);
  else console.log('Recintos borrados correctamente.');

  console.log('--- Proceso finalizado ---');
}

cleanup();
