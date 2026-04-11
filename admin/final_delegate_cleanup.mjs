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

async function finalCleanup() {
  console.log('--- Limpieza Final de Delegados Sin Recinto ---');

  // 1. Obtener los 34 delegados sin recinto
  const { data: militantes, error } = await supabase
    .from('militantes')
    .select('id, nombre, apellido_paterno, apellido_materno, ci, telefono')
    .is('recinto_id', null);

  if (error) {
    console.error(error);
    return;
  }

  // 2. Identificar a Boris y Jaime Aguilar
  const adminsToDelete = militantes.filter(m => {
    const full = `${m.nombre} ${m.apellido_paterno} ${m.apellido_materno}`.toUpperCase();
    return full.includes('BORIS') || (full.includes('JAIME') && full.includes('AGUILAR'));
  });

  const adminIds = adminsToDelete.map(a => a.id);

  if (adminIds.length > 0) {
    console.log(`Eliminando ${adminIds.length} administradores detectados en la lista de delegados...`);
    adminsToDelete.forEach(a => console.log(`- Boris/Jaime detectado: ${a.nombre} ${a.apellido_paterno} [ID: ${a.id}]`));
    
    const { error: dError } = await supabase
      .from('militantes')
      .delete()
      .in('id', adminIds);

    if (dError) console.error('Error al eliminar administradores:', dError);
    else console.log('Administradores eliminados de la lista de militantes.');
  }

  // 3. Generar la lista limpia del resto
  const { data: cleanList, error: cError } = await supabase
    .from('militantes')
    .select('nombre, apellido_paterno, apellido_materno, ci, telefono')
    .is('recinto_id', null)
    .order('apellido_paterno');

  if (cError) {
    console.error(cError);
    return;
  }

  console.log('\n--- LISTA FINAL DE DELEGADOS MANTENIDOS (Sin Recinto) ---');
  const report = cleanList.map((m, i) => {
    return `${i + 1}. ${m.apellido_paterno} ${m.apellido_materno} ${m.nombre} | CI: ${m.ci || '—'} | CEL: ${m.telefono || '—'}`;
  });

  fs.writeFileSync(path.join(__dirname, 'REPORTE_FINAL_DELEGADOS.txt'), report.join('\n'));
  console.log(`Se han guardado ${cleanList.length} delegados.`);
  console.log('Reporte generado en: REPORTE_FINAL_DELEGADOS.txt');
}

finalCleanup();
