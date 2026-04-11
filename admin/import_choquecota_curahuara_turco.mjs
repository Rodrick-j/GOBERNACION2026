import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 8,
    nombre: 'Choquecota',
    data: [
      ['Choquecota', 'Esc. Jose Ballivian', 3],
      ['Andapata',   'U.E. Andapata',        1],
    ]
  },
  {
    id: 9,
    nombre: 'Curahuara de Carangas',
    data: [
      ['Sajama',                'Col. Bolivia',           1],
      ['Caripe',                'U.E. Hacia El Mar',      1],
      ['Lagunas',               'U.E. Litoral B',         1],
      ['Curahuara de Carangas', 'U. E. Elizardo Pérez',   9],
    ]
  },
  {
    id: 10,
    nombre: 'Turco',
    data: [
      ['Macaya',                'Casa Comunal',                  1],
      ['Titiri',                'Nucleo Escolar Titiri',         1],
      ['Huajriri',              'U.E. Asuncion De Huajrire',      1],
      ['Chachacomani',          'U.E. Porvenir',                 2],
      ['Asunción de Laca Laca', 'U.E. Eduardo Avaroa',           1],
      ['Turco',                 'Esc. Central Turco',            5],
      ['Iruni',                 'Esc. Gualberto Villarroel Iruni', 1],
      ['Crucero',               'U.E. Nuevo Porvenir',           1],
      ['Cosapa',                'U.E. Nacional Cosapa',          2],
    ]
  }
]

async function importarMunicipio({ id, nombre, data }) {
  console.log(`\n${'='.repeat(50)}`)
  console.log(`📍 IMPORTANDO: ${nombre} (ID: ${id})`)
  const totalMesas = data.reduce((s, d) => s + d[2], 0)
  console.log(`   Recintos: ${data.length} | Mesas totales: ${totalMesas}\n`)

  const uniqueLocalidades = [...new Set(data.map(d => d[0]))]
  const zonaMap = {}

  // Crear zonas
  for (const loc of uniqueLocalidades) {
    const { data: z, error } = await supabase
      .from('zonas')
      .insert({ nombre: loc, municipio_id: id })
      .select('id').single()
    if (error) { console.error(`❌ Zona "${loc}":`, error.message); process.exit(1) }
    zonaMap[loc] = z.id
    console.log(`  ✅ Zona: "${loc}"`)
  }

  // Crear recintos y mesas
  let totalR = 0, totalM = 0
  for (const [localidad, recinto, numMesas] of data) {
    const { data: r, error: re } = await supabase
      .from('recintos')
      .insert({ nombre: recinto, zona_id: zonaMap[localidad] })
      .select('id').single()
    if (re) { console.error(`❌ Recinto "${recinto}":`, re.message); process.exit(1) }

    const mesas = Array.from({ length: numMesas }, (_, i) => ({
      numero: (i + 1).toString(),
      recinto_id: r.id
    }))
    const { error: me } = await supabase.from('mesas').insert(mesas)
    if (me) { console.error(`❌ Mesas "${recinto}":`, me.message); process.exit(1) }

    console.log(`  🏫 ${recinto.padEnd(50)} [${localidad}] → ${numMesas} mesa(s)`)
    totalR++; totalM += numMesas
  }

  console.log(`\n✅ ${nombre}: ${totalR} recintos, ${totalM} mesas creadas`)
  return { recintos: totalR, mesas: totalM }
}

async function main() {
  let grandTotalR = 0, grandTotalM = 0
  for (const muni of MUNICIPIOS) {
    const result = await importarMunicipio(muni)
    grandTotalR += result.recintos
    grandTotalM += result.mesas
  }

  // Verificación final
  console.log(`\n${'='.repeat(50)}`)
  console.log(`🎯 TOTAL GLOBAL CARGA: ${grandTotalR} recintos, ${grandTotalM} mesas`)

  const { count: capitalCheck } = await supabase
    .from('recintos').select('id', { count: 'exact', head: true })
    .in('zona_id',
      (await supabase.from('zonas').select('id').eq('municipio_id', 1).then(r => r.data?.map(z => z.id) || []))
    )
  console.log(`🔐 Capital (Oruro) intacta: ${capitalCheck} recintos`)
  console.log(`${'='.repeat(50)}`)
}

main()
