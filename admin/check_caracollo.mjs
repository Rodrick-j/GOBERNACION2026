import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

// 1. Encontrar ID de Caracollo
const { data: muni } = await supabase
  .from('municipios')
  .select('id, nombre')
  .ilike('nombre', '%caracollo%')
  .single()

if (!muni) { console.log('❌ Municipio Caracollo no encontrado'); process.exit(1) }
console.log(`✅ Municipio: ${muni.nombre} (ID: ${muni.id})`)

// 2. Ver zonas de Caracollo
const { data: zonas } = await supabase
  .from('zonas')
  .select('id, nombre')
  .eq('municipio_id', muni.id)

console.log(`\n📌 Localidades (Zonas) actuales: ${zonas?.length || 0}`)
zonas?.forEach(z => console.log(`   - ${z.nombre} (ID: ${z.id})`))

// 3. Ver recintos de Caracollo
const { data: recintos } = await supabase
  .from('recintos')
  .select('id, nombre, zona_id, zonas!inner(municipio_id)')
  .eq('zonas.municipio_id', muni.id)

console.log(`\n🏫 Recintos actuales: ${recintos?.length || 0}`)
recintos?.forEach(r => console.log(`   - ${r.nombre} (ID: ${r.id})`))

console.log('\n✅ Diagnóstico completo.')
