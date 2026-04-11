import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 27,
    nombre: 'Eucaliptus',
    data: [
      ['Eucaliptus',   'U.E. Benedeto Vincenti',           7],
      ['Amachuma',     'U.E. Amachuma',                     1],
      ['Alcamarca',    'U.E. Alcamarca',                    1],
      ['Huancaroma',   'Esc. Huancaroma',                   1],
      ['Quelcata',     'U.E. Quelcata',                     2],
      ['Machacamarca', 'U.E. Machacamarca',                 1],
      ['Eucaliptus',   'U.E. Metodista Calama (Tarucamarca)', 1],
    ]
  },
  {
    id: 28,
    nombre: 'Santiago de Andamarca',
    data: [
      ['Marka Andamarca',        'Esc. Sebastian Pagador', 4],
      ['Orinoca',                'U.E. Orinoca',           4],
      ['Eduardo Avaroa Marka',   'U.E. Mejillones',        3],
    ]
  },
  {
    id: 29,
    nombre: 'Belén de Andamarca',
    data: [
      ['Belén de Andamarca',   'Col. Tec. Humanistico Simon Bolivar', 2],
      ['Calama',               'Esc. Elizardo Perez',                1],
      ['Real Machacamarca',     'U.E. Bolivia',                       1],
      ['Cruz de Huayllamarca',  'Esc. Aniceto Arce',                  1],
    ]
  },
  {
    id: 30,
    nombre: 'San Pedro de Totora',
    data: [
      ['Totora',      'U.E. Totora',             4],
      ['Huacanapi',   'Esc. Franz Tamayo',       1],
      ['Marquirivi',  'Esc. Marquirivi',         1],
      ['Romerocota',  'U.E. Romerocota',         1],
      ['Crucero',     'U.E. Sebastian Pagador',  1],
      ['Calazaya',    'U. E. Nal. de Calazaya',  2],
      ['Culta',       'Esc. Litoral De Culta',   1],
      ['Vino Huta',   'U.E. Vino Huta',          1],
      ['Sora Sora',   'Esc. Central Sora Sora',  1],
      ['Villa Irpoco','U.E. Villa Irpoco',       1],
      ['Centro Revito','U.E. Centro Revito',      1],
    ]
  },
  {
    id: 31,
    nombre: 'Santiago de Huari',
    data: [
      ['Uru Uru Llapa Llapani',             'Esc. Llapallapani',         1],
      ['Villa Verde',                       'U. E. Villa Verde',         1],
      ['Lucumpaya',                         'U. E. Lucumpaya',           1],
      ['Villa nazacara',                    'U.E. Nazacara',             1],
      ['Santiago de Huari',                 'U. E. Gualberto Villarroel', 7],
      ['Condo C (C.San Pedro de Condo)',    'U.E. San Pedro de Condo',   3],
      ['Urmiri',                            'U. E. Urmiri De Quillacas', 1],
      ['Vichaj Lupe',                       'Esc. Vichaj Lupe',          2],
      ['Lagunillas',                         'Nucleo Marca Lagunillas',   3],
      ['Guadalupe',                          'Nucleo Escolar Bolivia',    1],
      ['Caico Bolivar',                      'Esc. Caico Bolivar',        1],
      ['Castilla Huma',                      'Esc. Castilla Huma',        1],
      ['Calacota',                           'Esc. Calacota',             1],
      ['Belén de Challamayo',                'U.E. Challamayo',           1],
      ['Comunidad Indígena Originaria de Condo K', 'Sala Comunal de Condo K', 1],
      ['Iscacollo',                          'Sede Social',               1],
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
