import XLSX from 'xlsx'
import fs from 'fs'

function simplify(str) {
  if (!str) return ''
  return str.toUpperCase()
    .replace(/U\.E\.|UNIDAD EDUCATIVA|COL\.|COLEGIO|U\. E\./g, '')
    .replace(/[^A-Z0-9]/g, '')
    .trim()
}

async function compareWithMigration() {
  console.log('--- CARGANDO DATOS DEL EXCEL ---')
  const workbook = XLSX.readFile('../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx')
  const excelRecintosRaw = new Set()
  const districtCounts = {}

  const districts = ['D-1', 'D-2', 'D-3', 'D-4', 'D-5']
  districts.forEach(name => {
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
        const clean = n.trim()
        excelRecintosRaw.add(clean)
        recs.add(clean)
      }
    })
    districtCounts[name] = recs.size
  })

  console.log('--- CARGANDO DATOS DE LA MIGRACIÓN (SQL) ---')
  const sqlFile = '../supabase/migrations/08_importacion_kml_recintos.sql'
  const sqlContent = fs.readFileSync(sqlFile, 'utf8')
  
  // Buscar patrones como: WHERE nombre ILIKE 'Oruro' ... INSERT INTO public.recintos ... VALUES ('Nombre Recinto', ...
  // Nota: El archivo usa bloques DO $$ con variables. Vamos a buscar los nombres de los recintos en las llamadas INSERT.
  
  const dbRecintos = []
  const recintoRegex = /VALUES\s*\(\s*'([^']+)',/g
  let match
  while ((match = recintoRegex.exec(sqlContent)) !== null) {
    dbRecintos.push(match[1])
  }

  console.log(`Total recintos en migración: ${dbRecintos.length}`)

  const matches = []
  const onlyInMigration = []
  const excelList = Array.from(excelRecintosRaw)

  dbRecintos.forEach(dbName => {
    const dbSimple = simplify(dbName)
    const match = excelList.find(ex => simplify(ex) === dbSimple)
    if (match) {
      matches.push({ dbName, excelName: match })
    } else {
      onlyInMigration.push(dbName)
    }
  })

  const onlyInExcel = excelList.filter(ex => !dbRecintos.some(db => simplify(db) === simplify(ex)))

  console.log('\n--- RESUMEN POR DISTRITO (EXCEL) ---')
  districts.forEach(d => console.log(`${d}: ${districtCounts[d] || 0} recintos`))

  console.log('\n--- RESULTADOS DE LA COMPARACIÓN ---')
  console.log(`✅ Coincidencias encontradas: ${matches.length}`)
  console.log(`❌ En DB/Migración pero NO en Excel: ${onlyInMigration.length}`)
  console.log(`⚠️ En Excel pero NO en DB: ${onlyInExcel.length}`)

  if (onlyInMigration.length > 0) {
    console.log('\n--- RECINTOS PARA BORRAR (SOLO EN DB) ---')
    // Solo mostramos los de Oruro (aunque la migración ya es mayormente de Oruro)
    onlyInMigration.sort().forEach(r => console.log(`- ${r}`))
  }
}

compareWithMigration()
