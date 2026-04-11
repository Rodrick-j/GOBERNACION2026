import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const MUNICIPIOS = [
  {
    id: 23,
    nombre: 'Sabaya',
    data: [
      ['Chulumani', 'Casa Comunal de Chulumani', 1],
      ['Japon', 'Casa Comunal', 1],
      ['Villa Tunari', 'Casa Comunal Villa Tunari', 1],
      ['Agua Rica', 'Casa Comunal', 1],
      ['Concepción Comujo', 'U. E. Concepcion Comujo', 1],
      ['Sabaya', 'Esc. Jose Maria Egues Cuellar', 2],
      ['Pacariza', 'Esc. Sebastian Pagador', 1],
      ['Pisiga Bolivar Sucre', 'U.E. Libertador Simon Bolivar', 3],
      ['Julo', 'Esc. Ildefonso Murguia', 2],
      ['Negrillos', 'Esc. German Busch', 1],
      ['Parajaya', 'Esc. Eduardo Avaroa', 1],
      ['Bella Vista', 'Esc. Jose Merida Montaño', 1],
      ['Sacabaya', 'Esc. Gualberto Villarroel', 1],
      ['San Antonio de Pitacollo', 'Esc. Pitacollo', 1],
      ['Quea Queani', 'U.E. Jose Antonio Arce', 1],
      ['Cruz de Huayllas', 'Esc. Felix Fernandez', 1],
      ['Villa Rosario', 'U.E. Maria Evans Cuellar', 1],
      ['Alaroco', 'U.E. Pedro Domingo Murillo', 1],
      ['Pagador', 'Esc. Veralines', 1],
      ['Miraflores', 'Casa Comunal', 1],
      ['Tunapa', 'Casa Comunal', 1],
      ['Nueva España Buen Retiro Ayllu Zacari Sabaya Frontera Mark', 'Casa Comunal', 1],
      ['Cahuana', 'Corregimiento de Cahuana', 1],
      ['Villa Vitalina', 'Corregimiento de Villa Vitalina', 2],
      ['San José de Pacocahua', 'Casa Comunal de Pacocahua', 1],
      ['Huancalle', 'Corregimiento de Huancalle', 1],
    ]
  },
  {
    id: 24,
    nombre: 'Coipasa',
    data: [
      ['Coipasa', 'U.E. Coipasa', 2],
    ]
  },
  {
    id: 25,
    nombre: 'Chipaya',
    data: [
      ['Chipaya', 'U.E. Santa Ana', 3],
      ['Ayparavi', 'Esc. Puente Topater', 1],
      ['Vestrullani', 'Casa Comunal de Vestrullani', 1],
    ]
  },
  {
    id: 26,
    nombre: 'Toledo',
    data: [
      ['Tijllacahua', 'U.E. Leoncio Mier Ávila', 1],
      ['Villa Cruce', 'Casa Comunal', 1],
      ['Toledo', 'U. E. Nacional Toledo', 5],
      ['Chuquiña', 'Esc. M. M. Vaca Guzman', 1],
      ['Challavito', 'Esc. Isac Porto Carrera', 1],
      ['Culluri', 'Esc. German Busch 1', 1],
      ['Chocarasi', 'U.E. Antonio Jose De Sucre', 1],
      ['Catuyo', 'Casa Comunal de Catuyo', 1],
      ['Untavi', 'Esc. Pumasara', 1],
      ['Cari Cari', 'Esc. Elizardo Perez 1', 1],
      ['Challa Cruz', 'Esc. German Busch II', 1],
      ['Collpa Huma', 'Esc. Eduardo Avaroa', 1],
      ['Sica Ullami', 'U.E. Bartolina Sisa', 1],
      ['Kulluri', 'U.E. Franz Tamayo', 1],
      ['Central Jauso', 'U.E. Marcelo Quiroga Santa Cruz', 1],
      ['Toma Toma', 'U. E. Gualberto Villarroel', 1],
      ['Central Molloco', 'Casa Comunal Central Molloco', 1],
      ['Comunidad Originaria San Geronimo de Jacha Ullami', 'Casa Comunal Jacha Ullami', 1],
      ['Machacamarca', 'Casa Comunal de Machacamarca', 1],
      ['Alto Saucari', 'Corregimiento Alto Saucari', 1],
      ['Tres Cruces', 'U. E. Tres Cruces', 1],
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
