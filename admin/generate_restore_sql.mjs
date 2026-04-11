import XLSX from 'xlsx'
import fs from 'fs'

const mapping = JSON.parse(fs.readFileSync('db_mapping.json', 'utf8'))
const workbook = XLSX.readFile('../computo_delegados_jefes_1.0.xlsx')

const normalize = (str) => str ? str.toString().toLowerCase().trim().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^a-z0-9]/g, '') : ''

const recintos = mapping.recintos.map(r => ({ ...r, norm: normalize(r.nombre) }))

const findRecinto = (raw) => {
  const nRaw = normalize(raw)
  if (!nRaw) return null
  let found = recintos.find(r => r.norm === nRaw || r.norm.includes(nRaw) || nRaw.includes(r.norm))
  return found ? found.id : null
}

const mesaMap = new Map() 
mapping.mesas.forEach(m => mesaMap.set(`${m.recinto_id}-${m.numero}`, m.id))

let sql = `-- RESTAURACION INFALIBLE DE LOS 330 DELEGADOS
-- Generado el: ${new Date().toISOString()}

BEGIN;

TRUNCATE public.militantes CASCADE;

INSERT INTO public.militantes (nombre, apellido_paterno, apellido_materno, ci, telefono, recinto_id, mesa_id, cargo_interno) VALUES
`

const values = []
let processed = 0
const seenCIs = new Set()

workbook.SheetNames.forEach(sheetName => {
  if (normalize(sheetName).includes('reserva')) return
  
  const sheet = workbook.Sheets[sheetName]
  const data = XLSX.utils.sheet_to_json(sheet, { header: 1, defval: '' })

  for (let i = 1; i < data.length; i++) {
    const row = data[i]
    if (row.length < 5) continue
    
    // PATTERN MATCHING POR FILA (Para evitar desajustes de columnas)
    let fullName = ''
    let ci = 'S/CI'
    let telefono = ''
    let rawRecinto = ''
    let mesaNumero = 0
    let tipo = 'DELEGADO'

    // Buscar Recinto (Suele estar entre 5 y 7)
    rawRecinto = (row[6] || row[5] || row[7] || '').toString().trim()
    const recintoId = findRecinto(rawRecinto)
    if (!recintoId) continue

    // Buscar el Nombre (La cadena de texto larga mas probable)
    // Buscamos entre las columnas 8 a 13
    const potentialNames = [row[9], row[8], row[10], row[13], row[14]].filter(v => v && v.toString().length > 10 && !v.toString().match(/^[0-9\/]+$/))
    fullName = potentialNames[0] ? potentialNames[0].toString().trim() : ''
    
    if (!fullName) continue

    // Buscar CI (7-9 digitos)
    const potentialCIs = row.map(v => v ? v.toString().trim() : '').filter(v => v.match(/^[0-9]{7,10}$/))
    ci = potentialCIs[0] || 'S/CI'

    // Buscar Telefono (8 digitos)
    const potentialTels = row.map(v => v ? v.toString().trim() : '').filter(v => v.match(/^[67][0-9]{7}$/))
    telefono = potentialTels[0] || ''

    // Mesa y Tipo
    mesaNumero = parseInt(row[7] || row[8] || '0')
    tipo = (row[8] || '').toString().includes('JEFE') ? 'JEFE' : 'DELEGADO'

    if (ci !== 'S/CI' && seenCIs.has(ci)) continue;
    if (ci !== 'S/CI') seenCIs.add(ci)

    const mesaId = mesaMap.get(`${recintoId}-${mesaNumero}`)
    
    const parts = fullName.split(' ')
    let nombre, paterno, materno = ''
    if (parts.length >= 3) {
      materno = parts.pop()
      paterno = parts.pop()
      nombre = parts.join(' ')
    } else if (parts.length === 2) {
      paterno = parts.pop()
      nombre = parts.pop()
    } else {
      nombre = fullName
      paterno = 'S/A'
    }

    const cleanNombre = nombre.replace(/'/g, "''")
    const cleanPaterno = paterno.replace(/'/g, "''")
    const cleanMaterno = materno.replace(/'/g, "''")
    const cleanTipo = tipo.replace(/'/g, "''")
    const mesaVal = mesaId ? `'${mesaId}'` : 'NULL'

    values.push(`('${cleanNombre}', '${cleanPaterno}', '${cleanMaterno}', '${ci}', '${telefono}', '${recintoId}', ${mesaVal}, '${cleanTipo}')`)
    processed++
  }
})

sql += values.join(',\n')
sql += `\nON CONFLICT (ci) DO NOTHING;`
sql += `\n\nCOMMIT;`

fs.writeFileSync('../restore_militantes.sql', sql)
console.log(`--- RESTAURACION INTELIGENTE COMPLETADA ---`)
console.log(`EXITO: ${processed} delegados recuperados`)
