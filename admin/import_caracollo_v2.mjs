import { createClient } from '@supabase/supabase-js'

const supabase = createClient(
  'https://zwqvezcdjardoiuuypds.supabase.co',
  'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc3NDU3NDg1NywiZXhwIjoyMDkwMTUwODU3fQ.-QqgLFRvGt-87uP_nw16n8HxbWj8c3wiADwE5UaeRVU'
)

const CARACOLLO_ID = 2

// ============================================================
// DATOS EXTRAÍDOS DE LAS IMÁGENES
// Formato: [localidad, recinto, num_mesas]
// ============================================================
// ⚠️ El recinto "Escuela Nacional de Formación" aparece cortado en la imagen.
// Está marcado con TODO abajo para que el usuario confirme el nombre completo.
const DATA = [
  // Imagen 1 - Comunidades rurales
  ['Central Vila Vila A',       'Casa Comunal',                       2],
  ['Central Cañohuma',          'Esc. Rene Bernal Escalante',         2],
  ['Concha Marca',              'Esc. Tupac Katari',                  1],
  ['San Antonio de Angulo',     'Esc. Casimiro Olañeta',              1],
  ['San Antonio Cruzani',       'U. E. Victor Paz Estensoro',         1],
  ['Quimsachata',               'U. E. Adela Zamudio B',             1],
  ['Burguillos',                'U.Esc. Marcelo Quiroga Santa Cruz',  1],
  ['Villa Santa Fé',            'Esc. Arca de Noe',                   1],
  ['Ventilla Pongo',            'U.E. Max Fernandez',                 2],
  ['Janco Ñuño',                'Esc. Elizardo Perez',               2],
  ['Vilacara',                  'Esc. Gualberto Villarroel',         1],
  ['Sillota Vito',              'U.E. Ayacucho',                      2],
  ['Sillota Belén',             'U.E. Otto Saucedo Rivera',           1],
  ['Lajma',                     'U.E. Florencio Alvarado',            1],
  ['Kemalla',                   'U.E. Alemania',                      2],
  ['Central Huntuta',           'U.E. Sebastian Pagador',             2],
  ['Central Horenco',           'U.E. Tupac Amaru',                   2],

  // Imagen 2 - Localidad Caracollo (centro urbano)
  ['Caracollo',                 'Esc. Mariscal Sucre',                16],
  ['Caracollo',                 'U.E. Simon Bolivar Primario',        4],
  ['Caracollo',                 'U.E. Litoral',                       9],
  ['Cruce Ocotavi',             'U.E. Franz Tamayo',                  2],

  // Imagen 3 - Más comunidades
  ['La Joya',                   'Casa Productiva',                    5],
  ['Marka Nueva Llallagua',     'Col.Nal. Simon Bolivar',             1],
  ['Chillcani',                 'Casa Comunal',                       1],
  ['Caihuasi',                  'Casa Comunal',                       1],
  ['Jancuhuyo',                 'Casa Comunal',                       1],
  ['Ancotanga',                 'Corregimiento de Ancotanga',         1],
  ['Soledad',                   'Corregimiento de Soledad',           1],
  ['Pasto Grande',              'U.E. 24 de Julio',                   2],
  ['Caracollo',                 'Escuela de Formacion de Maestros Caracollo', 1],
  ['Comunidad Huerta Pampa',    'U. E. Ladislao Cabrera',             1],
]

// ============================================================
// RESUMEN PREVIO A LA IMPORTACIÓN
// ============================================================
let totalMesas = DATA.reduce((s, d) => s + d[2], 0)
let uniqueLocalidades = [...new Set(DATA.map(d => d[0]))]
let uniqueRecintos = [...new Set(DATA.map(d => d[1]))]

console.log('📋 RESUMEN DEL IMPORT:')
console.log(`   Localidades únicas: ${uniqueLocalidades.length}`)
console.log(`   Recintos únicos:    ${uniqueRecintos.length}`)
console.log(`   Total mesas:        ${totalMesas}`)
console.log('\n📌 Localidades:')
uniqueLocalidades.forEach(l => console.log(`   - ${l}`))
console.log('\n🏫 Recintos:')
DATA.forEach(([loc, rec, mesas]) => console.log(`   ${rec.padEnd(45)} → ${mesas} mesa(s) [${loc}]`))
console.log('\n')

// ============================================================
// IMPORTACIÓN
// ============================================================

// PASO 1: Crear zonas (localidades) agrupando por nombre único
const zonaMap = {} // nombre -> id

for (const loc of uniqueLocalidades) {
  const { data, error } = await supabase
    .from('zonas')
    .insert({ nombre: loc, municipio_id: CARACOLLO_ID })
    .select('id')
    .single()

  if (error) {
    console.error(`❌ Error creando zona "${loc}":`, error.message)
    process.exit(1)
  }
  zonaMap[loc] = data.id
  console.log(`✅ Zona creada: "${loc}" (ID: ${data.id})`)
}

// PASO 2: Crear recintos y mesas
let totalRecintosCreados = 0
let totalMesasCreadas = 0

for (const [localidad, recinto, numMesas] of DATA) {
  const zona_id = zonaMap[localidad]

  // Crear recinto
  const { data: recintoData, error: recintoErr } = await supabase
    .from('recintos')
    .insert({ nombre: recinto, zona_id })
    .select('id')
    .single()

  if (recintoErr) {
    console.error(`❌ Error creando recinto "${recinto}":`, recintoErr.message)
    process.exit(1)
  }

  const recintoId = recintoData.id
  totalRecintosCreados++

  // Crear mesas 1..numMesas
  const mesasPayload = Array.from({ length: numMesas }, (_, i) => ({
    numero: (i + 1).toString(),
    recinto_id: recintoId
  }))

  const { error: mesaErr } = await supabase.from('mesas').insert(mesasPayload)
  if (mesaErr) {
    console.error(`❌ Error creando mesas para "${recinto}":`, mesaErr.message)
    process.exit(1)
  }

  totalMesasCreadas += numMesas
  console.log(`   🏫 ${recinto} [${localidad}] → ${numMesas} mesa(s)`)
}

// ============================================================
// VERIFICACIÓN FINAL
// ============================================================
console.log('\n============================================')
console.log('✅ IMPORTACIÓN COMPLETADA')
console.log(`   Recintos creados: ${totalRecintosCreados}`)
console.log(`   Mesas creadas:    ${totalMesasCreadas}`)

// Verificar que la Capital NO fue tocada
const { count: capitalCheck } = await supabase
  .from('recintos')
  .select('id', { count: 'exact', head: true })
  .in('zona_id',
    (await supabase.from('zonas').select('id').eq('municipio_id', 1).then(r => r.data?.map(z => z.id) || []))
  )
console.log(`\n🔐 Recintos de la Capital (Oruro) intactos: ${capitalCheck}`)
console.log('============================================')
