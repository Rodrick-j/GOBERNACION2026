import { createClient } from '@supabase/supabase-js'
import fs from 'fs'

const supabaseUrl = 'https://zwqvezcdjardoiuuypds.supabase.co'
const supabaseKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp3cXZlemNkamFyZG9pdXV5cGRzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ1NzQ4NTcsImV4cCI6MjA5MDE1MDg1N30.kIwzWxmRPXLPQhj4DbeaJEPEchnWfPWN7IHlJh6gpKk'

const supabase = createClient(supabaseUrl, supabaseKey)

async function main() {
  console.log('--- EXTRACCION DE MAPEO DB ---')
  
  // 1. Obtener Recintos
  const { data: recintos, error: rError } = await supabase
    .from('recintos')
    .select('id, nombre')
  
  if (rError) {
    console.error('Error recintos:', rError)
    process.exit(1)
  }

  // 2. Obtener Mesas
  const { data: mesas, error: mError } = await supabase
    .from('mesas')
    .select('id, numero, recinto_id')
  
  if (mError) {
    console.error('Error mesas:', mError)
    process.exit(1)
  }

  const mapping = {
    recintos: recintos,
    mesas: mesas
  }

  fs.writeFileSync('db_mapping.json', JSON.stringify(mapping, null, 2))
  console.log('Mapeo guardado en db_mapping.json')
  console.log(`Recintos leídos: ${recintos.length}`)
  console.log(`Mesas leídas: ${mesas.length}`)
}

main()
