import { createClient } from '@supabase/supabase-js'
import fs from 'fs'

const envContent = fs.readFileSync('./.env.local', 'utf8')
const env = {}
envContent.split('\n').forEach(line => {
  const [key, ...valueParts] = line.split('=')
  if (key && valueParts.length > 0) env[key.trim()] = valueParts.join('=').trim()
})

const supabase = createClient(env.NEXT_PUBLIC_SUPABASE_URL, env.SUPABASE_SERVICE_ROLE_KEY)

async function getOruroId() {
  const { data } = await supabase.from('municipios').select('id, nombre').ilike('nombre', 'Oruro').single()
  console.log('ID MUNICIPIO ORURO:', data ? data.id : 'No encontrado')
}
getOruroId()
