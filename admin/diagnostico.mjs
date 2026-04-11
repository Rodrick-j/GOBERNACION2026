import { createClient } from '@supabase/supabase-js'
import fs from 'fs'

const envPath = './.env.local'
let credentials = {}
if (fs.existsSync(envPath)) {
  const envContent = fs.readFileSync(envPath, 'utf8')
  envContent.split('\n').forEach(line => {
    const [key, ...valueParts] = line.split('=')
    if (key && valueParts.length > 0) {
      credentials[key.trim()] = valueParts.join('=').trim()
    }
  })
}

const supabase = createClient(credentials.NEXT_PUBLIC_SUPABASE_URL, credentials.NEXT_PUBLIC_SUPABASE_ANON_KEY)

async function diagnostic() {
  console.log('--- DIAGNOSTICO DE DATOS v4 ---')
  
  const { count: countRecintos } = await supabase.from('recintos').select('*', { count: 'exact', head: true })
  console.log('Recintos total:', countRecintos)

  const { count: countZonas } = await supabase.from('zonas').select('*', { count: 'exact', head: true })
  console.log('Zonas total:', countZonas)

  const { count: countMunis } = await supabase.from('municipios').select('*', { count: 'exact', head: true })
  console.log('Municipios total:', countMunis)

  const { data: sampleRecinto } = await supabase.from('recintos').select('nombre, zona_id').limit(1)
  console.log('Sample Recinto:', sampleRecinto)
}

diagnostic()
