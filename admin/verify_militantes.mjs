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

async function verify() {
  const { data: militantes, error } = await supabase
    .from('militantes')
    .select('id, nombre, recinto_id, recintos(nombre, zonas(municipios(nombre, provincias(nombre))))');

  if (error) {
    console.error(error);
    return;
  }

  console.log(`Total delegados registrados: ${militantes.length}`);
  
  const outsiders = militantes.filter(m => {
    if (!m.recintos) return true; // Sin recinto (podría ser un problema o un administrador)
    const prov = m.recintos?.zonas?.municipios?.provincias?.nombre?.toUpperCase();
    const muni = m.recintos?.zonas?.municipios?.nombre?.toUpperCase();
    return prov !== 'CERCADO' || muni !== 'ORURO';
  });

  if (outsiders.length === 0) {
    console.log('CONFIRMADO: Todos los delegados pertenecen a la Capital (Cercado - Oruro).');
  } else {
    console.log(`ALERTA: Se encontraron ${outsiders.length} delegados que no pertenecen a la capital.`);
    outsiders.forEach(o => console.log(`- [${o.id}] ${o.nombre} | Recinto: ${o.recintos?.nombre || 'SIN RECINTO'}`));
  }
}

verify();
