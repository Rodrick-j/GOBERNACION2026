import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 4,
    nombre: 'Soracachi (Paria)',
    data: [
      ['K\'asa Huasa',            'U. E. K\'Asa Huasa',                        2],
      ['Condorchinoca',           'Esc. Seccional Condorchinoca',              2],
      ['Central Cullcupampa',     'Esc. Multigrado Cullcupampa',               1],
      ['Calapata',                'U. E. Calapata',                            1],
      ['Pisaqueri',               'U. Esc. Simon Bolivar',                     2],
      ['Collpa',                  'Esc. Litoral',                              1],
      ['Cruce Cohani',            'U. E. Mcal. Antonio Jose De Sucre',         1],
      ['Soracachi',               'Col. Nal. Mixto Soracachi',                 5],
      ['Jatita',                  'U. E. Jatita',                              1],
      ['Paria',                   'Esc. Central Paria',                        3],
      ['San Juan Pampa',          'Esc. Seccional San Juan Pampa',             2],
      ['Guardaña',                'Col. Eduardo Avaroa',                       3],
      ['Cachi Cachi',             'Esc. Cachi Cachi',                          2],
      ['Jachuyo',                 'Esc. Elizardo Perez',                       2],
      ['Huayña Pasto Grande',     'U.E. Huayño Pasto Grande',                 3],
      ['Iruma',                   'Col. Nal. Iruma',                           2],
      ['Lequepalca',              'Esc. Simon Bolivar',                        1],
      ['Micayani',                'Esc. Simon Bolivar',                        1], // mismo nombre, distinta localidad = otro recinto
      ['Tolapalca',               'U.E. Mariscal Sucre Tolapalca',            2],
      ['Banderani',               'Esc. Carlos Beltran Morales',               2],
      ['Sepulturas',              'U.E. Teniente Jose Rosendo Bullain Renjel', 5],
      ['Challapampita',           'U.E. Nacional Mejillones',                  2],
      ['Obrajes',                 'U.E. Obrajes',                              1],
      ['Comunidad Amachuma Catuyo','U. E. Amachuma Catuyo',                   1],
    ]
  },
  {
    id: 5,
    nombre: 'Challapata',
    data: [
      ['Challapata',              'U. E. Republica Argentina',                13],
      ['Machoca Churacani',       'U. E. Churacani',                           1],
      ['Central Aguas Calientes', 'U. E. Cruce Aguas Calientes',              2],
      ['Uru Murato Wilañeque',    'U. E. Wilañeque',                          1],
      ['Cayachata',               'U. E. Cayachata',                           1],
      ['Cochuyo (Ayllu Collana)', 'U. E. Cochuyo',                            1],
      ['Chiritambo',              'U. E. Chiritambo',                          1],
      ['Challapata',              'U. E. Eduardo Avaroa',                     10],
      ['Cacachaca',               'Col. Nemecio Barrientos',                   7],
      ['Culta',                   'Esc. Gualberto Villarroel',                 1],
      ['Cruce Culta',             'Col. Simon Bolivar',                        3],
      ['Ancacato',                'U.E. German Busch',                         1],
      ['Huancarani',              'U.E. Huancarani',                           1],
      ['Huancané',                'U.E. Huancane',                             3],
      ['Thola Palca',             'U.E. Tolapalca',                            2],
      ['Challapata',              'U. E. San Juan de Dios',                    9],
      ['Challapata',              'U.E. Mons. Ricardo Beni Moro',              9],
      ['Challapata',              'U.E. Antofagasta',                          7],
      ['Cusumi',                  'U.E. Cusumi',                               1],
      ['Jancoñuño (Challapata)',  'U.E. Jancoñuño',                           1],
      ['Río Verde',               'U.E. Rio Verde',                            1],
      ['Challapampa Grande',      'U.E. Catavicollo',                          2],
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

// Ejecutar imports en secuencia
let grandTotalR = 0, grandTotalM = 0
for (const muni of MUNICIPIOS) {
  const result = await importarMunicipio(muni)
  grandTotalR += result.recintos
  grandTotalM += result.mesas
}

// Verificación final
console.log(`\n${'='.repeat(50)}`)
console.log(`🎯 TOTAL GLOBAL: ${grandTotalR} recintos, ${grandTotalM} mesas`)

const { count: capitalCheck } = await supabase
  .from('recintos').select('id', { count: 'exact', head: true })
  .in('zona_id',
    (await supabase.from('zonas').select('id').eq('municipio_id', 1).then(r => r.data?.map(z => z.id) || []))
  )
console.log(`🔐 Capital (Oruro) intacta: ${capitalCheck} recintos`)
console.log(`${'='.repeat(50)}`)
