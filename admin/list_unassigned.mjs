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

async function list() {
  const { data: militantes, error } = await supabase
    .from('militantes')
    .select('nombre, apellido_paterno, apellido_materno, ci')
    .is('recinto_id', null)
    .order('apellido_paterno');

  if (error) {
    console.error(error);
    return;
  }

  militantes.forEach((m, index) => {
    console.log(`${index + 1}. ${m.apellido_paterno} ${m.apellido_materno} ${m.nombre} | CI: ${m.ci || '—'}`);
  });
}

list();
