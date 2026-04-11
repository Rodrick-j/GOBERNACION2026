import { createClient } from '@supabase/supabase-js'

const SUPABASE_URL = 'https://zwqvezcdjardoiuuypds.supabase.co'
const SUPABASE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY)

async function fix() {
    console.log('--- BUSCANDO REGISTROS DAÑADOS ---');
    const { data: corrupted, error } = await supabase
        .from('militantes')
        .select('id, ci, nombre, cargo_interno, recinto_id, mesa_id')
        .like('cargo_interno', '{%');

    if (error) {
        console.error('Error:', error);
        return;
    }

    if (!corrupted || corrupted.length === 0) {
        console.log('No hay registros dañados.');
        return;
    }

    console.log(`Se encontraron ${corrupted.length} registros con cargo corrupto.`);

    for (const mil of corrupted) {
        console.log(`Corregiendo a: ${mil.nombre} (CI: ${mil.ci})`);
        
        // Intentar recuperar de logs
        const { data: logs } = await supabase
            .from('logs_auditoria')
            .select('datos_previos')
            .eq('tabla', 'militantes')
            .eq('registro_id', mil.id)
            .order('fecha', { ascending: false })
            .limit(5);

        let originalCargo = null;
        if (logs) {
            for (const log of logs) {
                if (log.datos_previos?.cargo_interno && !log.datos_previos.cargo_interno.startsWith('{')) {
                    originalCargo = log.datos_previos.cargo_interno;
                    break;
                }
            }
        }

        // Si no se encuentra en logs, inferir
        if (!originalCargo) {
            if (mil.recinto_id && !mil.mesa_id) {
                originalCargo = 'JEFE DE RECINTO';
            } else if (mil.mesa_id) {
                originalCargo = 'DELEGADO TITULAR'; // Asunción segura
            } else {
                originalCargo = 'MILITANTE';
            }
        }

        console.log(`-> Restaurando cargo a: ${originalCargo}`);
        
        const { error: updateError } = await supabase
            .from('militantes')
            .update({ cargo_interno: originalCargo })
            .eq('id', mil.id);

        if (updateError) {
            console.error(`Error actualizando ${mil.ci}:`, updateError);
        } else {
            console.log(`✓ ${mil.ci} restaurado.`);
        }
    }
}

fix();
