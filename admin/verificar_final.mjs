import { createClient } from '@supabase/supabase-js'
import fs from 'fs'

const envContent = fs.readFileSync('./.env.local', 'utf8')
const env = {}
envContent.split('\n').forEach(line => {
  const [key, ...valueParts] = line.split('=')
  if (key && valueParts.length > 0) env[key.trim()] = valueParts.join('=').trim()
})

const supabase = createClient(env.NEXT_PUBLIC_SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY)

async function verify() {
  console.log('--- VERIFICACIÓN DE RESULTADOS ---')
  
  const { data: recintos } = await supabase
    .from('recintos')
    .select('id, nombre, distrito, zonas!inner(municipio_id)')
    .eq('zonas.municipio_id', 1)

  const stats = {}
  recintos.forEach(r => {
    const d = r.distrito || 'SIN DISTRITO'
    stats[d] = (stats[d] || 0) + 1
  })

  console.log('Recintos por Distrito en DB:', stats)
  console.log('Total Recintos en Oruro Capital:', recintos.length)
}

verify()
