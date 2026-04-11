import { createClient } from '@supabase/supabase-js'
import XLSX from 'xlsx'
import fs from 'fs'

// Manual env parser
const envContent = fs.readFileSync('./.env.local', 'utf8')
const processEnv = {}
envContent.split('\n').forEach(line => {
  const [key, ...valueParts] = line.split('=')
  if (key && valueParts.length > 0) {
    processEnv[key.trim()] = valueParts.join('=').trim()
  }
})

const supabase = createClient(processEnv.NEXT_PUBLIC_SUPABASE_URL, processEnv.NEXT_PUBLIC_SUPABASE_ANON_KEY)

async function analyzeDistricts() {
  const filePath = '../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx'
  const workbook = XLSX.readFile(filePath)
  
  // Encontrar las hojas que EMPIECEN con D-1, D-2, etc. (por si tienen espacios)
  const districtSheets = workbook.SheetNames.filter(name => 
    ['D-1', 'D-2', 'D-3', 'D-4', 'D-5'].some(d => name.trim().startsWith(d))
  )
  console.log('Hojas reales encontradas:', districtSheets)
  
  const excelRecintos = new Set()
  const districtCounts = {}

  districtSheets.forEach(sheetName => {
    const sheet = workbook.Sheets[sheetName]
    const data = XLSX.utils.sheet_to_json(sheet, { header: 1 })
    
    // Buscar la cabecera ignorando mayúsculas/minúsculas
    const headerRowIdx = data.findIndex(row => 
      row && row.some(cell => cell && String(cell).toUpperCase().includes('RECINTO'))
    )
    
    if (headerRowIdx === -1) {
       console.log(`No se encontró cabecera en ${sheetName}`)
       return
    }

    const rowHeader = data[headerRowIdx]
    const recintoIdx = rowHeader.findIndex(cell => cell && String(cell).toUpperCase().includes('RECINTO'))
    
    const sheetRecintos = new Set()
    data.slice(headerRowIdx + 1).forEach(row => {
      const name = row[recintoIdx]
      if (name && typeof name === 'string' && name.trim() && name.trim() !== 'RECINTO') {
        const cleanName = name.trim().toUpperCase()
        excelRecintos.add(cleanName)
        sheetRecintos.add(cleanName)
      }
    })
    districtCounts[sheetName] = sheetRecintos.size
  })

  // 2. Fetch DB Recintos (from Oruro)
  const { data: dbRecintosRaw } = await supabase
    .from('recintos')
    .select('id, nombre, zonas(municipios(nombre))')
  
  const dbRecintos = dbRecintosRaw
    .filter(r => r.zonas?.municipios?.nombre.toUpperCase().includes('ORURO'))
    .map(r => ({ id: r.id, nombre: r.nombre.trim().toUpperCase() }))

  const matches = []
  const onlyInExcel = Array.from(excelRecintos).filter(ext => !dbRecintos.some(db => db.nombre === ext))
  const onlyInDB = dbRecintos.filter(db => !Array.from(excelRecintos).includes(db.nombre))

  dbRecintos.forEach(db => {
    if (Array.from(excelRecintos).includes(db.nombre)) {
      matches.push(db.nombre)
    }
  })

  console.log('--- RESUMEN POR DISTRITO (EXCEL) ---')
  for (const [dist, count] of Object.entries(districtCounts)) {
    console.log(`${dist}: ${count} recintos`)
  }

  console.log('\n--- RESULTADOS DE LA COMPARACIÓN ---')
  console.log(`✅ Coinciden perfectamente: ${matches.length}`)
  console.log(`⚠️ Solo en Excel (Faltan en DB): ${onlyInExcel.length}`)
  console.log(`❌ Solo en DB (A borrar): ${onlyInDB.length}`)

  if (onlyInDB.length > 0) {
    console.log('\n--- RECINTOS A BORRAR (SOLO ESTÁN EN DB) ---')
    onlyInDB.forEach(r => console.log(`- ${r.nombre} (ID: ${r.id})`))
  }

  if (onlyInExcel.length > 0) {
    console.log('\n--- RECINTOS QUE FALTAN EN DB (SOLO ESTÁN EN EXCEL) ---')
    onlyInExcel.forEach(r => console.log(`+ ${r}`))
  }
}

analyzeDistricts()
