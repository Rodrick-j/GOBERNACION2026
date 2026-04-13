import { createClient } from '@supabase/supabase-js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const envContent = fs.readFileSync(path.resolve(__dirname, '.env.local'), 'utf-8');
const env = {};
envContent.split('\n').forEach(line => {
  if (line.trim().startsWith('#') || !line.includes('=')) return;
  const [key, ...rest] = line.split('=');
  env[key.trim()] = rest.join('=').trim();
});

const supabase = createClient(
  env.NEXT_PUBLIC_SUPABASE_URL,
  env.SUPABASE_SERVICE_ROLE_KEY
);

async function check() {
  const { data: totalData, error: totalError } = await supabase
    .from('recintos')
    .select('*');
    
  if (totalError) return console.error('Error:', totalError);
  
  const total = totalData.length;
  const withLatLon = totalData.filter(r => r.lat != null && r.lon != null);
  const withLocationPoint = totalData.filter(r => r.location != null);
  
  console.log(`Total de recintos en la base de datos: ${total}`);
  console.log(`Recintos con campos lat y lon llenos: ${withLatLon.length}`);
  console.log(`Recintos con el campo 'location' lleno: ${withLocationPoint.length}`);
}

check();
