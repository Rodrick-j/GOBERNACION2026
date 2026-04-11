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

async function finalReport() {
  const workbook = XLSX.readFile('../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx')
  const districtSheets = ['D-1', 'D-2', 'D-3', 'D-4', 'D-5']
  const excelRecintos = new Set()
  const districtCounts = {}

  districtSheets.forEach(name => {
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
        const clean = n.trim().toUpperCase()
        excelRecintos.add(clean)
        recs.add(clean)
      }
    })
    districtCounts[name] = recs.size
  })

  const { data: dbRecintosRaw } = await supabase
    .from('recintos')
    .select('id, nombre, zonas(municipios(nombre))')
  
  const dbRecintos = dbRecintosRaw
    .filter(r => r.zonas?.municipios?.nombre.toUpperCase().includes('ORURO'))
    .map(r => ({ id: r.id, nombre: r.nombre.trim().toUpperCase() }))

  const matches = dbRecintos.filter(db => Array.from(excelRecintos).includes(db.nombre))
  const onlyInDB = dbRecintos.filter(db => !Array.from(excelRecintos).includes(db.nombre))
  const onlyInExcel = Array.from(excelRecintos).filter(ext => !dbRecintos.some(db => db.nombre === ext))

  console.log('--- RESUMEN FINAL ---')
  console.log('Distrito 1:', districtCounts['D-1'])
  console.log('Distrito 2:', districtCounts['D-2'])
  console.log('Distrito 3:', districtCounts['D-3'])
  console.log('Distrito 4:', districtCounts['D-4'])
  console.log('Distrito 5:', districtCounts['D-5'])
  console.log('Total matches:', matches.length)
  console.log('Para borrar (Solo en DB):', onlyInDB.length)
  onlyInDB.forEach(r => console.log(`BORRAR: ${r.nombre} (ID: ${r.id})`))
  console.log('Faltan en DB (Solo en Excel):', onlyInExcel.length)
  onlyInExcel.forEach(r => console.log(`FALTA: ${r}`))
}

finalReport()
