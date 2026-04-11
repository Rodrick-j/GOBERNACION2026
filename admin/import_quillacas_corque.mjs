import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 6,
    nombre: 'Santuario de Quillacas',
    data: [
      ['Santuario de Quillacas', 'U.E. Santuario de Quillacas', 5],
      ['Sevaruyo',              'Col. Nal. Mixto Sevaruyo',      4],
      ['Soraga',                'Esc. Soraga',                   2],
    ]
  },
  {
    id: 7,
    nombre: 'Corque',
    data: [
      ['Andapata Lupe',         'Esc. Central Andapata Lupe',    1],
      ['Humamarca',             'U.E. Humamarca',                1],
      ['Condoriri (Ayllu Copiasa)', 'U. E. Condoriri',             1],
      ['Villa Remedios',        'Esc. Seccional Villa Remedios', 1],
      ['Huayllapacha',          'U.E. Huayllapacha',             1],
      ['Corque',                'Col. Jose Trifiro',             6],
      ['San José de Cala',      'Esc. Rafael Pabon',             2],
      ['Opoqueri',              'Proyecto Cristian Childrens',   2],
      ['San Antonio de Nor Cala','U. E. San Antonio',            1],
      ['Payoco',                'Esc. German Busch',             1],
      ['Caracota',              'U.E. Ismael Montes',            1],
      ['Janko kala',             'Nucleo Jancocala',              1],
      ['Pomata',                'U.E. Franz Tamayo',             1],
      ['Villa Esperanza',       'U. E. Franz Tamayo Villa Esperanza', 2],
      ['San Pedro de Huaylloco','U.E. Huaylloco',                1],
      ['Villa Tarucachi',       'U.E. Villa Tarucachi',          1],
      ['Laca Laca Quita Quita', 'Col. Quita Quita',              1],
      ['Co.Central V.Copacabana','U.E. Villa Copacabana',        1],
      ['Villa Nueva',           'Esc. Seccional Villa Nueva',    1],
      ['Comunidad Centro Bolívar del Ayllu Mallcunaca', 'U. E. Pichacani', 1],
      ['Comunidad Antacahua',    'Casa Comunal Antacahua',        1],
      ['Comunidad Ancaravi',     'U. E. Ancaravi',                1],
      ['Comunidad Originaria de Playa Verde del Ayllu Huacalluma', 'U. E. Playa Verde', 1],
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
