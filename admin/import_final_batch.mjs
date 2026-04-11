import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 32,
    nombre: 'La Rivera',
    data: [
      ['La Rivera', 'U.E. La Rivera', 2],
    ]
  },
  {
    id: 33,
    nombre: 'Todos Santos',
    data: [
      ['Todos Santos', 'U.E. Eduardo Avaroa', 2],
    ]
  },
  {
    id: 34,
    nombre: 'Carangas',
    data: [
      ['Carangas', 'Esc. Eliodoro Villazon', 2],
    ]
  },
  {
    id: 35,
    nombre: 'Huayllamarca',
    data: [
      ['Romero Huma',             'U. E. Mejillones',          1],
      ['Chuquichambi',           'U.E. Pedro Domingo Murillo', 2],
      ['San Miguel',             'U. E. San Miguel',          2],
      ['Llanquera Marka',        'Col. Llanquera',            2],
      ['Belén de Choquecota',    'U.E. Sebastian Pagador',    1],
      ['Tunupa',                 'Esc. Tunupa',               1],
      ['Bella Vista Marka',      'Esc. German Busch',         1],
      ['Chojñohuma',             'Col. Chojñohuma',           1],
      ['Puerto Ñequeta',         'Esc. Jesus Belen',          1],
      ['Mitma Marka',            'Casa Comunal Mitma Marka',  1],
      ['Santiago de Huayllamarca', 'Col. José Mérida Montaño', 3],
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
