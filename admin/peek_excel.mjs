import XLSX from 'xlsx'
import fs from 'fs'

const filePath = '../DISTRITOS Y AREA RUAL PLANILLAS REGISTRO 2DA VUELTA.xlsx'
if (!fs.existsSync(filePath)) {
  console.error('El archivo no existe en la ruta:', filePath)
  process.exit(1)
}

const workbook = XLSX.readFile(filePath)
console.log('Hojas detectadas:', workbook.SheetNames)

const sheetName = workbook.SheetNames[0]
console.log(`\n--- VISTA PREVIA: ${sheetName} ---`)
const sheet = workbook.Sheets[sheetName]
const data = XLSX.utils.sheet_to_json(sheet, { header: 1 })

data.slice(0, 15).forEach((row, i) => {
  console.log(`Fila ${i}:`, row)
})
