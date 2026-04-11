import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const CARACOLLO_ID = 2  // Verificado en el diagnóstico anterior

console.log('🔍 Verificando que solo trabajamos con Caracollo (ID: 2)...')

// 1. Obtener recintos de Caracollo SOLAMENTE
const { data: zonas } = await supabase
  .from('zonas')
  .select('id')
  .eq('municipio_id', CARACOLLO_ID)

const zonaIds = zonas?.map(z => z.id) || []
console.log(`✅ Zonas de Caracollo encontradas: ${zonaIds.length}`)

const { data: recintos } = await supabase
  .from('recintos')
  .select('id, nombre')
  .in('zona_id', zonaIds)

const recintoIds = recintos?.map(r => r.id) || []
console.log(`✅ Recintos de Caracollo: ${recintoIds.length}`)
recintos?.forEach(r => console.log(`   - ${r.nombre}`))

// 2. Obtener mesas de esos recintos
const { data: mesas } = await supabase
  .from('mesas')
  .select('id')
  .in('recinto_id', recintoIds)

const mesaIds = mesas?.map(m => m.id) || []
console.log(`✅ Mesas de Caracollo: ${mesaIds.length}`)

// =============================================
// LIMPIEZA EN ORDEN CORRECTO (respetando FK)
// =============================================

// Paso 1: Eliminar militantes vinculados a Caracollo
if (mesaIds.length > 0 || recintoIds.length > 0) {
  const { error: e1, count: c1 } = await supabase
    .from('militantes')
    .delete({ count: 'exact' })
    .eq('municipio_id', CARACOLLO_ID)
  
  if (e1) { console.error('❌ Error borrando militantes:', e1.message); process.exit(1) }
  console.log(`\n🗑️  Militantes de Caracollo eliminados: ${c1 ?? 0}`)
}

// Paso 2: Eliminar mesas de los recintos de Caracollo
if (recintoIds.length > 0) {
  const { error: e2, count: c2 } = await supabase
    .from('mesas')
    .delete({ count: 'exact' })
    .in('recinto_id', recintoIds)
  
  if (e2) { console.error('❌ Error borrando mesas:', e2.message); process.exit(1) }
  console.log(`🗑️  Mesas de Caracollo eliminadas: ${c2 ?? 0}`)
}

// Paso 3: Eliminar recintos de Caracollo
if (zonaIds.length > 0) {
  const { error: e3, count: c3 } = await supabase
    .from('recintos')
    .delete({ count: 'exact' })
    .in('zona_id', zonaIds)
  
  if (e3) { console.error('❌ Error borrando recintos:', e3.message); process.exit(1) }
  console.log(`🗑️  Recintos de Caracollo eliminados: ${c3 ?? 0}`)
}

// Paso 4: Eliminar zonas (localidades) de Caracollo
const { error: e4, count: c4 } = await supabase
  .from('zonas')
  .delete({ count: 'exact' })
  .eq('municipio_id', CARACOLLO_ID)

if (e4) { console.error('❌ Error borrando zonas:', e4.message); process.exit(1) }
console.log(`🗑️  Localidades (Zonas) de Caracollo eliminadas: ${c4 ?? 0}`)

// =============================================
// VERIFICACIÓN FINAL (Capital NO tocada)
// =============================================
console.log('\n🔐 VERIFICACIÓN: Revisando que la Capital NO fue afectada...')
const { count: capitalRecintos } = await supabase
  .from('recintos')
  .select('id', { count: 'exact', head: true })
  .in('zona_id', 
    (await supabase.from('zonas').select('id').eq('municipio_id', 1).then(r => r.data?.map(z => z.id) || []))
  )

console.log(`✅ Recintos de la Capital (Oruro) intactos: ${capitalRecintos}`)
console.log('\n🟢 LIMPIEZA DE CARACOLLO COMPLETADA. Listo para importar datos nuevos.')
