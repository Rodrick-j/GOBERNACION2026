import { createClient } from '@supabase/supabase-js'
import XLSX from 'xlsx'
import fs from 'fs'
// Manual env parser instead of dotenv dependency
const envPath = './.env.local'
if (fs.existsSync(envPath)) {
  const envContent = fs.readFileSync(envPath, 'utf8')
  envContent.split('\n').forEach(line => {
    const [key, ...valueParts] = line.split('=')
    if (key && valueParts.length > 0) {
      process.env[key.trim()] = valueParts.join('=').trim()
    }
  })
}

const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL
const supabaseAnonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY

if (!supabaseUrl || !supabaseAnonKey) {
  console.error('Error: No se encontraron las credenciales de Supabase en .env.local')
  process.exit(1)
}

const supabase = createClient(supabaseUrl, supabaseAnonKey)

async function exportRecintosProvincias() {
  console.log('Consultando base de datos...')
  
  const { data, error } = await supabase
    .from('recintos')
    .select(`
      nombre,
      zonas (
        municipios (
          nombre
        )
      ),
      mesas (
        id
      )
    `)
    .not('zonas.municipios.nombre', 'ilike', '%Oruro%')

  if (error) {
    console.error('Error al consultar:', error)
    return
  }

  // Filtrar manualmente por si acaso el join de Supabase no filtró bien el nivel profundo
  const filteredData = data.filter(r => 
    r.zonas && 
    r.zonas.municipios && 
    !r.zonas.municipios.nombre.toLowerCase().includes('oruro')
  )

  const report = filteredData.map(r => ({
    'Municipio': r.zonas.municipios.nombre,
    'Recinto': r.nombre,
    'Cantidad de Mesas': r.mesas ? r.mesas.length : 0
  }))

  // Ordenar por municipio
  report.sort((a, b) => a.Municipio.localeCompare(b.Municipio))

  console.log(`Generando Excel con ${report.length} recintos...`)

  const ws = XLSX.utils.json_to_sheet(report)
  const wb = XLSX.utils.book_new()
  XLSX.utils.book_append_sheet(wb, ws, 'Recintos Provincias')

  const fileName = 'recintos_provincias_oruro.xlsx'
  XLSX.writeFile(wb, `../${fileName}`)

  console.log(`✅ Archivo generado exitosamente: ${fileName}`)
}

exportRecintosProvincias()
