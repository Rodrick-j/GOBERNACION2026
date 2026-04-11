import XLSX from 'xlsx'
import fs from 'fs'

const filePath = '../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx'
const workbook = XLSX.readFile(filePath)
const districts = ['D-1', 'D-2', 'D-3', 'D-4', 'D-5']

console.log('--- CONTEO POR JEFES DE RECINTO ---')

const jefeRecintos = new Set()

districts.forEach(d => {
  const sheet = workbook.Sheets[d]
  if (!sheet) return
  const data = XLSX.utils.sheet_to_json(sheet, { header: 1 })
  const hIdx = data.findIndex(row => row && row.some(c => c && String(c).toUpperCase().includes('RECINTO')))
  if (hIdx === -1) return
  
  const cargoIdx = data[hIdx].findIndex(c => c && String(c).toUpperCase().includes('CARGO'))
  const recintoIdx = data[hIdx].findIndex(c => c && String(c).toUpperCase().includes('RECINTO'))
  
  let sheetJefes = 0
  data.slice(hIdx + 1).forEach(row => {
    const cargo = row[cargoIdx]
    const recinto = row[recintoIdx]
    if (cargo && String(cargo).toUpperCase().includes('JEFE') && recinto) {
      jefeRecintos.add(recinto.trim().toUpperCase())
      sheetJefes++
    }
  })
  console.log(`Distrito ${d}: ${sheetJefes} jefes encontrados.`)
})

console.log(`\nTOTAL RECINTOS ÚNICOS (Basado en Jefes): ${jefeRecintos.size}`)
