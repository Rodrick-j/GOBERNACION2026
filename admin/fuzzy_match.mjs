import { createClient } from '@supabase/supabase-js'
import XLSX from 'xlsx'
import fs from 'fs'

const envContent = fs.readFileSync('./.env.local', 'utf8')
const processEnv = {}
envContent.split('\n').forEach(line => {
  const [key, ...valueParts] = line.split('=')
  if (key && valueParts.length > 0) {
    processEnv[key.trim()] = valueParts.join('=').trim()
  }
})

const supabase = createClient(processEnv.NEXT_PUBLIC_SUPABASE_URL, processEnv.NEXT_PUBLIC_SUPABASE_ANON_KEY)

function simplify(str) {
  return str.toUpperCase()
    .replace(/U\.E\.|UNIDAD EDUCATIVA|COL\.|COLEGIO|U\. E\./g, '') // Quitar prefijos comunes
    .replace(/[^A-Z0-9]/g, '') // Quitar espacios y símbolos
    .trim()
}

async function fuzzyMatch() {
  const workbook = XLSX.readFile('../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx')
  const excelRecintosRaw = new Set()
  const districtCounts = {}

  ['D-1', 'D-2', 'D-3', 'D-4', 'D-5'].forEach(name => {
    const sheet = workbook.Sheets[name]
    if (!sheet) return
    const data = XLSX.utils.sheet_to_json(sheet, { header: 1 })
    const hIdx = data.findIndex(row => row && row.some(c => c && String(c).toUpperCase().includes('RECINTO')))
    if (hIdx === -1) return
    const rIdx = data[hIdx].findIndex(c => c && String(c).toUpperCase().includes('RECINTO'))
    const recs = new Set()
    data.slice(hIdx + 1).forEach(row => {
      const n = row[rIdx]
      if (n && typeof n === 'string' && n.trim() && n.trim() !== 'RECINTO') {
        excelRecintosRaw.add(n.trim())
        recs.add(n.trim())
      }
    })
    districtCounts[name] = recs.size
  })

  const { data: dbRecintosRaw } = await supabase
    .from('recintos')
    .select('id, nombre, zonas(municipios(nombre))')
  
  const dbRecintos = dbRecintosRaw
    .filter(r => r.zonas?.municipios?.nombre.toUpperCase().includes('ORURO'))

  const matches = []
  const onlyInDB = []
  const excelList = Array.from(excelRecintosRaw)

  dbRecintos.forEach(db => {
    const dbSimple = simplify(db.nombre)
    const match = excelList.find(ex => simplify(ex) === dbSimple)
    if (match) {
      matches.push({ dbId: db.id, dbName: db.nombre, excelName: match })
    } else {
      onlyInDB.push(db)
    }
  })

  const onlyInExcel = excelList.filter(ex => !dbRecintos.some(db => simplify(db.nombre) === simplify(ex)))

  console.log('--- REPORTE MEJORADO (CON COINCIDENCIA FLEXIBLE) ---')
  for (const [dist, count] of Object.entries(districtCounts)) {
    console.log(`${dist}: ${count} recintos`)
  }
  
  console.log('\n✅ Coincidencias encontradas:', matches.length)
  console.log('❌ Solo en DB (Posibles a borrar):', onlyInDB.length)
  onlyInDB.forEach(r => console.log(`- ${r.nombre} (ID: ${r.id})`))
  
  console.log('\n⚠️ Solo en Excel (Nuevos o muy distintos):', onlyInExcel.length)
  onlyInExcel.slice(0, 10).forEach(r => console.log(`+ ${r}`))
  if (onlyInExcel.length > 10) console.log(`... y ${onlyInExcel.length - 10} más.`)
}

fuzzyMatch()
