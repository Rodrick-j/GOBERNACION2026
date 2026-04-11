import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 11,
    nombre: 'Huachacalla',
    data: [
      ['Huachacalla', 'U. E. Narciso Campero', 6],
    ]
  },
  {
    id: 12,
    nombre: 'Escara',
    data: [
      ['Centro Berlin',          'Casa Comunal',              1],
      ['Escara',                 'U.E. Franz Tamayo',         4],
      ['Payrumani del Litoral', 'Casa Comunal de Payrumani', 1],
    ]
  },
  {
    id: 13,
    nombre: 'Cruz de Machacamarca',
    data: [
      ['Avaroa',                 'Casa Comunal',         1],
      ['Cruz de Machacamarca',   'U. E. Simón Bolívar',  2],
      ['Huayllas',               'Casa Comunal de Huayllas', 1],
      ['Florida',                'Casa Comunal de Florida', 1],
    ]
  },
  {
    id: 14,
    nombre: 'Yunguyo del Litoral',
    data: [
      ['Yunguyo del Litoral', 'Esc. Jose Ballivian', 1],
    ]
  },
  {
    id: 15,
    nombre: 'Esmeralda',
    data: [
      ['Romero Pampa', 'U.E. Pedro Domingo Murillo', 1],
      ['Belén',         'Esc. Sebastian Pagador',     1],
      ['Peña Peñani',   'Corregimiento de Peña Peñani', 1],
      ['Esmeralda',     'Corregimiento de Esmeralda', 1],
    ]
  },
  {
    id: 16,
    nombre: 'Poopó',
    data: [
      ['Puñaca',           'Esc. Puñaca',                   1],
      ['Cayumalliri',      'U.E. Libertador Simon Bolivar', 1],
      ['Villa Poopo',      'Esc. Ismael Montes',           12],
      ['Tolapampa',        'Esc. Eduardo Avaroa',           1],
      ['Venta y Media',    'U.E. Hernando Siles',           3],
      ['Coripata',         'Esc. Mariscal Sucre',           1],
      ['Catavi',           'U.E. German Busch',             1],
      ['Central Callipampa','U.E. Simón Bolívar',           1],
    ]
  },
  {
    id: 17,
    nombre: 'Pazña',
    data: [
      ['Pazña',   'Col. Oscar Unzaga De La Vega', 4],
      ['Urmiri',  'U.E. Rafael Pabon',            1],
      ['Peñas',   'Esc. Mariscal Sucre',          3],
      ['Totoral', 'U. E. Simón Bolívar',          3],
      ['Avicaya', 'U.E. Guillermo Gutierrez',      2],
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
  console.log(`🎯 TOTAL GLOBAL ESTA CARGA: ${grandTotalR} recintos, ${grandTotalM} mesas`)

  const { count: capitalCheck } = await supabase
    .from('recintos').select('id', { count: 'exact', head: true })
    .in('zona_id',
      (await supabase.from('zonas').select('id').eq('municipio_id', 1).then(r => r.data?.map(z => z.id) || []))
    )
  console.log(`🔐 Capital (Oruro) intacta: ${capitalCheck} recintos`)
  console.log(`${'='.repeat(50)}`)
}

main()
