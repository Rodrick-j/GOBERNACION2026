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

const MUNICIPIO_ID = 2; // Caracollo

const data = [
  { localidad: 'Central Vila Vila A', recinto: 'Casa Comunal', mesas: [1, 2] },
  { localidad: 'Central Cañohuma', recinto: 'Esc. Rene Bernal Escalante', mesas: [1, 2] },
  { localidad: 'Concha Marca', recinto: 'Esc. Tupac Katari', mesas: [1] },
  { localidad: 'San Antonio de Angulo', recinto: 'Esc. Casimiro Olañeta', mesas: [1] },
  { localidad: 'San Antonio Cruzani', recinto: 'U. E. Victor Paz Estensoro', mesas: [1] },
  { localidad: 'Quimsachata', recinto: 'U. E. Adela Zamudio B', mesas: [1] },
  { localidad: 'Burguillos', recinto: 'U.Esc. Marcelo Quiroga Santa Cruz', mesas: [1] },
  { localidad: 'Villa Santa Fé', recinto: 'Esc. Arca de Noe', mesas: [1] },
  { localidad: 'Ventilla Pongo', recinto: 'U.E. Max Fernandez', mesas: [1, 2] },
  { localidad: 'Janco Ñuño', recinto: 'Esc. Elizardo Perez', mesas: [1, 2] },
  { localidad: 'Vilacara', recinto: 'Esc. Gualberto Villarroel', mesas: [1] },
  { localidad: 'Sillota Vito', recinto: 'U.E. Ayacucho', mesas: [1, 2] },
  { localidad: 'Sillota Belén', recinto: 'U.E. Otto Saucedo Rivera', mesas: [1] },
  { localidad: 'Lajma', recinto: 'U.E. Florencio Alvarado', mesas: [1] },
  { localidad: 'Kemalla', recinto: 'U.E. Alemania', mesas: [1, 2] },
  { localidad: 'Central Huntuta', recinto: 'U.E. Sebastian Pagador', mesas: [1, 2] },
  { localidad: 'Central Horenco', recinto: 'U.E. Tupac Amaru', mesas: [1, 2] },
];

async function runImport() {
  console.log('Iniciando importación para Caracollo...');

  for (const item of data) {
    console.log(`Procesando: ${item.localidad} - ${item.recinto}`);

    // 1. Asegurar Zona (Localidad)
    let { data: zona, error: zError } = await supabase
      .from('zonas')
      .select('id')
      .eq('municipio_id', MUNICIPIO_ID)
      .ilike('nombre', item.localidad)
      .single();

    if (zError && zError.code !== 'PGRST116') {
      console.error('Error al buscar zona:', zError);
      continue;
    }

    if (!zona) {
      const { data: newZona, error: niError } = await supabase
        .from('zonas')
        .insert([{ nombre: item.localidad, municipio_id: MUNICIPIO_ID }])
        .select()
        .single();
      
      if (niError) {
        console.error('Error al crear zona:', niError);
        continue;
      }
      zona = newZona;
      console.log(`Zona creada: ${zona.nombre}`);
    }

    // 2. Asegurar Recinto
    let { data: recinto, error: rError } = await supabase
      .from('recintos')
      .select('id')
      .eq('zona_id', zona.id)
      .ilike('nombre', item.recinto)
      .single();

    if (rError && rError.code !== 'PGRST116') {
      console.error('Error al buscar recinto:', rError);
      continue;
    }

    if (!recinto) {
      const { data: newRecinto, error: nrError } = await supabase
        .from('recintos')
        .insert([{ nombre: item.recinto, zona_id: zona.id }])
        .select()
        .single();
      
      if (nrError) {
        console.error('Error al crear recinto:', nrError);
        continue;
      }
      recinto = newRecinto;
      console.log(`Recinto creado: ${recinto.nombre}`);
    }

    // 3. Crear Mesas
    for (const mesaNum of item.mesas) {
      // Verificar si ya existe
      const { data: existingMesa } = await supabase
        .from('mesas')
        .select('id')
        .eq('recinto_id', recinto.id)
        .eq('numero', mesaNum.toString())
        .single();

      if (!existingMesa) {
        const { error: mError } = await supabase
          .from('mesas')
          .insert([{ numero: mesaNum.toString(), recinto_id: recinto.id }]);
        
        if (mError) {
          console.error(`Error al crear mesa ${mesaNum}:`, mError);
        } else {
          console.log(`Mesa ${mesaNum} creada para ${item.recinto}`);
        }
      }
    }
  }

  console.log('Importación finalizada.');
}

runImport();
