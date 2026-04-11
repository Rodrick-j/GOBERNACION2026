import { createClient } from '@supabase/supabase-js'
import XLSX from 'xlsx'
import fs from 'fs'

const envContent = fs.readFileSync('./.env.local', 'utf8')
const env = {}
envContent.split('\n').forEach(line => {
  const [key, ...valueParts] = line.split('=')
  if (key && valueParts.length > 0) env[key.trim()] = valueParts.join('=').trim()
})

const supabase = createClient(env.NEXT_PUBLIC_SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY)

function simplify(str) {
  if (!str) return ''
  return str.toUpperCase()
    .replace(/U\.E\.|UNIDAD EDUCATIVA|COL\.|COLEGIO|U\. E\./g, '')
    .replace(/[^A-Z0-9]/g, '')
    .trim()
}

async function syncDistritos() {
  console.log('🚀 Iniciando Sincronización de Recintos (Capital Oruro)...')
  
  // 1. Cargar Excel
  const workbook = XLSX.readFile('../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx')
  const excelRecintos = [] // { name, district }
  const districts = ['D-1', 'D-2', 'D-3', 'D-4', 'D-5']
  
  districts.forEach(d => {
    const sheet = workbook.Sheets[d]
    if (!sheet) return
    const data = XLSX.utils.sheet_to_json(sheet, { header: 1 })
    const hIdx = data.findIndex(row => row && row.some(c => c && String(c).toUpperCase().includes('RECINTO')))
    if (hIdx === -1) return
    const rIdx = data[hIdx].findIndex(c => c && String(c).toUpperCase().includes('RECINTO'))
    
    const sheetNames = new Set()
    data.slice(hIdx + 1).forEach(row => {
      const n = row[rIdx]
      if (n && typeof n === 'string' && n.trim() && n.trim() !== 'RECINTO') {
        const name = n.trim()
        if (!sheetNames.has(name.toUpperCase())) {
          excelRecintos.push({ name, district: d.replace('D-', 'DISTRITO ') })
          sheetNames.add(name.toUpperCase())
        }
      }
    })
  })

  console.log(`📊 Recintos encontrados en Excel: ${excelRecintos.length}`)

  // 2. Cargar DB
  const { data: dbRecintosRaw } = await supabase
    .from('recintos')
    .select('id, nombre, zonas!inner(municipio_id)')
    .eq('zonas.municipio_id', 1)

  console.log(`🗄️ Recintos actuales en Oruro (DB): ${dbRecintosRaw.length}`)

  const matchedIds = new Set()
  const toCreate = []
  const updatedCount = 0

  // 3. Procesar Pareos y Actualizaciones
  for (const ex of excelRecintos) {
    const exSimple = simplify(ex.name)
    const match = dbRecintosRaw.find(db => simplify(db.nombre) === exSimple)
    
    if (match) {
      console.log(`🔗 Emparejado: ${ex.name} -> ${match.nombre} [ID: ${match.id}]`)
      const { error } = await supabase
        .from('recintos')
        .update({ 
          nombre: ex.name, 
          distrito: ex.district 
        })
        .eq('id', match.id)
      
      if (error) console.error(`Error actualizando ID ${match.id}:`, error)
      matchedIds.add(match.id)
    } else {
      toCreate.push(ex)
    }
  }

  // 4. Crear los que faltan
  if (toCreate.length > 0) {
    console.log(`\n✨ Creando ${toCreate.length} recintos nuevos...`)
    
    // Necesitamos una zona válida para Oruro
    const { data: zona } = await supabase.from('zonas').select('id').eq('municipio_id', 1).limit(1).single()
    const defaultZonaId = zona ? zona.id : null

    if (!defaultZonaId) {
      console.error('❌ Error: No se encontró ninguna zona para Oruro capital.')
      return
    }

    for (const ex of toCreate) {
      console.log(`+ Creando: ${ex.name} (${ex.district})`)
      const { data: newRec, error } = await supabase
        .from('recintos')
        .insert({
          nombre: ex.name,
          distrito: ex.district,
          zona_id: defaultZonaId
        })
        .select()
        .single()
      
      if (error) console.error(`Error creando ${ex.name}:`, error)
      else if (newRec) matchedIds.add(newRec.id)
    }
  }

  // 5. Limpieza de Sobrantes
  const toDelete = dbRecintosRaw.filter(db => !matchedIds.has(db.id))
  if (toDelete.length > 0) {
    console.log(`\n🧹 Limpiando ${toDelete.length} recintos sobrantes...`)
    
    for (const db of toDelete) {
      console.log(`- Eliminando sobrante: ${db.nombre} [ID: ${db.id}]`)
      
      // Desvincular militantes
      await supabase
        .from('militantes')
        .update({ recinto_id: null, mesa_id: null })
        .eq('recinto_id', db.id)
      
      // Borrar recinto
      const { error } = await supabase.from('recintos').delete().eq('id', db.id)
      if (error) console.error(`Error eliminando ID ${db.id}:`, error)
    }
  }

  console.log('\n✅ PROCESO FINALIZADO CON ÉXITO.')
}

syncDistritos()
