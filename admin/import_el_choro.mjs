import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIO_ID = 3  // El Choro
const MUNICIPIO_NOMBRE = 'El Choro'

const DATA = [
  ['El Choro',               'Esc. Sebastian Pagador',          3],
  ['San Pedro de Challacollo','Esc. Jose Ballivian',             3],
  ['San Felipe de Chaytavi', 'U. E. San Felipe de Chaitavi',    1],
  ['Rancho Grande',          'U.E. Rancho Grande',              2],
  ['Crucero Belén',          'U.E. Crucero Belén',              2],
]

const totalMesas = DATA.reduce((s, d) => s + d[2], 0)
const uniqueLocalidades = [...new Set(DATA.map(d => d[0]))]

console.log(`📋 IMPORT: ${MUNICIPIO_NOMBRE}`)
console.log(`   Recintos: ${DATA.length} | Mesas: ${totalMesas}\n`)

const zonaMap = {}

for (const loc of uniqueLocalidades) {
  const { data, error } = await supabase
    .from('zonas')
    .insert({ nombre: loc, municipio_id: MUNICIPIO_ID })
    .select('id').single()
  if (error) { console.error(`❌ Zona "${loc}":`, error.message); process.exit(1) }
  zonaMap[loc] = data.id
  console.log(`✅ Zona: "${loc}" (ID: ${data.id})`)
}

let totalR = 0, totalM = 0
for (const [localidad, recinto, numMesas] of DATA) {
  const { data: r, error: re } = await supabase
    .from('recintos')
    .insert({ nombre: recinto, zona_id: zonaMap[localidad] })
    .select('id').single()
  if (re) { console.error(`❌ Recinto "${recinto}":`, re.message); process.exit(1) }

  const mesas = Array.from({ length: numMesas }, (_, i) => ({ numero: (i+1).toString(), recinto_id: r.id }))
  const { error: me } = await supabase.from('mesas').insert(mesas)
  if (me) { console.error(`❌ Mesas "${recinto}":`, me.message); process.exit(1) }

  console.log(`   🏫 ${recinto} [${localidad}] → ${numMesas} mesa(s)`)
  totalR++; totalM += numMesas
}

console.log(`\n✅ COMPLETADO: ${totalR} recintos, ${totalM} mesas`)

// Verificar Capital intacta
const { count } = await supabase.from('recintos').select('id', { count: 'exact', head: true })
  .in('zona_id', (await supabase.from('zonas').select('id').eq('municipio_id', 1).then(r => r.data?.map(z=>z.id)||[])))
console.log(`🔐 Capital (Oruro) intacta: ${count} recintos`)
