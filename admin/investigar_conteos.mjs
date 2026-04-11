import XLSX from 'xlsx'
import fs from 'fs'

const filePath = '../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx'
const workbook = XLSX.readFile(filePath)
const districts = ['D-1', 'D-2', 'D-3', 'D-4', 'D-5']

console.log('--- LISTADO DE RECINTOS DETECTADOS POR DISTRITO ---')

const allUniqueNames = new Set()

districts.forEach(d => {
  const sheet = workbook.Sheets[d]
  if (!sheet) return
  const data = XLSX.utils.sheet_to_json(sheet, { header: 1 })
  const hIdx = data.findIndex(row => row && row.some(c => c && String(c).toUpperCase().includes('RECINTO')))
  if (hIdx === -1) return
  const rIdx = data[hIdx].findIndex(c => c && String(c).toUpperCase().includes('RECINTO'))
  
  const sheetNames = new Set()
  console.log(`\nDistrito ${d}:`)
  
  data.slice(hIdx + 1).forEach(row => {
    const n = row[rIdx]
    if (n && typeof n === 'string' && n.trim() && n.trim().toUpperCase() !== 'RECINTO') {
      const name = n.trim()
      // Evitar contar filas que parecen totales o subtotales
      if (name.toUpperCase().includes('TOTAL') || name.toUpperCase().includes('SUBTOTAL') || name.toUpperCase().includes('PLANILLA')) {
         return
      }
      if (!sheetNames.has(name.toUpperCase())) {
        console.log(`  - ${name}`)
        sheetNames.add(name.toUpperCase())
        allUniqueNames.add(name.toUpperCase())
      }
    }
  })
  console.log(`  Subtotal: ${sheetNames.size}`)
})

console.log(`\nTOTAL GLOBAL ÚNICOS: ${allUniqueNames.size}`)
