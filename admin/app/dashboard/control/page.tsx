'use client'
import { useEffect, useState, useCallback } from 'react'
import { supabase } from '@/lib/supabase'
import {
  Vote, CheckCircle, Clock, AlertTriangle,
  Upload, Loader2, Search, RefreshCw
} from 'lucide-react'

type ResumenMunicipio = {
  municipio_id: number
  municipio: string
  provincia: string
  total_mesas: number
  mesas_reportadas: number
  mesas_pendientes: number
  total_jachajakisa: number
  total_patria: number
  total_blancos: number
  total_nulos: number
  total_votos: number
  pct_jachajakisa: number
  pct_patria: number
}

// Cache persistente en memoria para navegación instantánea
let CACHE_CONTROL: ResumenMunicipio[] | null = null;

export default function ControlPage() {
  const [data, setData] = useState<ResumenMunicipio[]>(CACHE_CONTROL || [])
  const [loading, setLoading] = useState(!CACHE_CONTROL)
  const [search, setSearch] = useState('')
  const [filterProvincia, setFilterProvincia] = useState('')
  const [filterMunicipio, setFilterMunicipio] = useState('')
  const [provincias, setProvincias] = useState<string[]>([])
  const [municipiosProv, setMunicipiosProv] = useState<string[]>([])
  const [mounted, setMounted] = useState(false)
  const [lastUpdate, setLastUpdate] = useState(new Date())

  const fetchData = useCallback(async () => {
    if (!CACHE_CONTROL) setLoading(true)
    const { data: rows } = await supabase
      .from('resumen_por_municipio')
      .select('*')
      .order('total_votos', { ascending: false })
    if (rows) {
      setData(rows as any[])
      CACHE_CONTROL = rows as any[]
    }
    setLastUpdate(new Date())
    setLoading(false)
  }, [])

  useEffect(() => {
    setMounted(true)
    fetchData()
    const interval = setInterval(fetchData, 30000)
    return () => clearInterval(interval)
  }, [fetchData])

  // Cargar lista de provincias al inicio
  useEffect(() => {
    supabase.from('provincias').select('nombre').order('nombre')
      .then(({ data: r }: { data: any[] | null }) => {
          if (r) setProvincias(r.map((x: any) => x.nombre))
      })
  }, [])

  // Cuando cambia la provincia, cargar sus municipios
  useEffect(() => {
    setFilterMunicipio('')
    if (!filterProvincia) { setMunicipiosProv([]); return }
    supabase
      .from('municipios')
      .select('nombre, provincias!inner(nombre)')
      .eq('provincias.nombre', filterProvincia)
      .order('nombre')
      .then(({ data: r }: { data: any[] | null }) => {
          if (r) setMunicipiosProv(r.map((x: any) => x.nombre))
      })
  }, [filterProvincia])

  const filtered = data.filter(d => {
    if (search && !d.municipio.toLowerCase().includes(search.toLowerCase()) && !d.provincia.toLowerCase().includes(search.toLowerCase())) return false
    if (filterProvincia && d.provincia !== filterProvincia) return false
    if (filterMunicipio && d.municipio !== filterMunicipio) return false
    return true
  })

  // Totales globales
  const totales = filtered.reduce((acc, r) => ({
    mesas: acc.mesas + r.total_mesas,
    reportadas: acc.reportadas + r.mesas_reportadas,
    jach: acc.jach + r.total_jachajakisa,
    patria: acc.patria + r.total_patria,
    blancos: acc.blancos + r.total_blancos,
    nulos: acc.nulos + r.total_nulos,
  }), { mesas:0, reportadas:0, jach:0, patria:0, blancos:0, nulos:0 })

  const pctCobertura = totales.mesas > 0 ? ((totales.reportadas/totales.mesas)*100).toFixed(1) : '0.0'
  const validosTotal = totales.jach + totales.patria
  const pctJach = validosTotal > 0 ? ((totales.jach/validosTotal)*100).toFixed(1) : '0.0'
  const pctPatria = validosTotal > 0 ? ((totales.patria/validosTotal)*100).toFixed(1) : '0.0'

  return (
    <div>
      {/* Header */}
      <div style={{ display:'flex', justifyContent:'space-between', alignItems:'flex-start', marginBottom:24 }}>
        <div>
          <h1 style={{ fontSize:22, fontWeight:800, marginBottom:6 }}>
            <Vote size={22} style={{ display:'inline', verticalAlign:'middle', marginRight:8 }} />
            Control Electoral
          </h1>
          <p style={{ fontSize:14, color:'var(--text-secondary)' }}>
            Resultados en tiempo real por municipio ·{' '}
            <span suppressHydrationWarning>
              {mounted ? `Última actualización: ${lastUpdate.toLocaleTimeString('es-BO')}` : ''}
            </span>
          </p>
        </div>
        <button className="btn btn-outline" onClick={fetchData}>
          <RefreshCw size={15} />
          Actualizar
        </button>
      </div>

      {/* Resumen global */}
      <div style={{ display:'grid', gridTemplateColumns:'repeat(4,1fr)', gap:14, marginBottom:20 }}>
        {[
          { label:'Cobertura Mesas', value:`${totales.reportadas}/${totales.mesas}`, sub:`${pctCobertura}%`, color:'#2ecc71' },
          { label:'JACHAJAKISA', value:totales.jach.toLocaleString(), sub:`${pctJach}% válidos`, color:'#f5c518' },
          { label:'PATRIA-ORURO', value:totales.patria.toLocaleString(), sub:`${pctPatria}% válidos`, color:'#e63946' },
          { label:'Blancos + Nulos', value:(totales.blancos+totales.nulos).toLocaleString(), sub:`Total impugnados`, color:'#8899bb' },
        ].map(k => (
          <div key={k.label} className="kpi-card">
            <div style={{ fontSize:26, fontWeight:800, color:k.color, marginBottom:4 }}>{k.value}</div>
            <div style={{ fontSize:13, fontWeight:600, marginBottom:2 }}>{k.label}</div>
            <div style={{ fontSize:12, color:'var(--text-secondary)' }}>{k.sub}</div>
          </div>
        ))}
      </div>

      {/* VS Bar global */}
      <div className="card" style={{ marginBottom:20, padding:'16px 20px' }}>
        <div style={{ display:'flex', justifyContent:'space-between', marginBottom:8 }}>
          <span style={{ fontSize:13, fontWeight:700, color:'#f5c518' }}>JACHAJAKISA {pctJach}%</span>
          <span style={{ fontSize:13, fontWeight:700, color:'#e63946' }}>PATRIA-ORURO {pctPatria}%</span>
        </div>
        <div className="progress-bar" style={{ height:12 }}>
          <div style={{
            height:'100%', display:'flex', borderRadius:6, overflow:'hidden'
          }}>
            <div style={{ width:`${pctJach}%`, background:'linear-gradient(90deg,#f5c518,#e6b800)', transition:'width 1s ease' }} />
            <div style={{ flex:1, background:'linear-gradient(90deg,#e63946,#c82333)' }} />
          </div>
        </div>
      </div>

      {/* Filtros */}
      <div style={{ marginBottom:14 }}>
        <div style={{ display:'flex', gap:12, alignItems:'center', flexWrap:'wrap' }}>
          {/* BUSCADOR — NO TOCAR */}
          <div style={{ position:'relative', flex:1, minWidth:220 }}>
            <Search size={15} style={{ position:'absolute', left:12, top:'50%', transform:'translateY(-50%)', color:'var(--text-secondary)' }} />
            <input className="input" style={{ paddingLeft:36 }} placeholder="Buscar municipio o provincia..." value={search} onChange={e=>setSearch(e.target.value)} />
          </div>

          {/* FILTRO PROVINCIA */}
          <select
            className="input"
            style={{ width:190 }}
            value={filterProvincia}
            onChange={e => setFilterProvincia(e.target.value)}
          >
            <option value="">Todas las provincias</option>
            {provincias.map(p => <option key={p} value={p}>{p}</option>)}
          </select>

          {/* FILTRO MUNICIPIO — se activa solo si hay provincia seleccionada */}
          <select
            className="input"
            style={{ width:190 }}
            value={filterMunicipio}
            onChange={e => setFilterMunicipio(e.target.value)}
            disabled={!filterProvincia}
          >
            <option value="">{filterProvincia ? 'Todos los municipios' : '— Elige provincia primero —'}</option>
            {municipiosProv.map(m => <option key={m} value={m}>{m}</option>)}
          </select>

          {/* Limpiar filtros */}
          {(filterProvincia || filterMunicipio) && (
            <button
              className="btn btn-outline"
              style={{ whiteSpace:'nowrap', fontSize:12 }}
              onClick={() => { setFilterProvincia(''); setFilterMunicipio('') }}
            >
              ✕ Limpiar
            </button>
          )}
        </div>
      </div>

      {/* Tabla municipios */}
      <div className="card" style={{ padding:0 }}>
        <div className="table-container">
          {loading ? (
            <div style={{ padding:40, textAlign:'center', color:'var(--text-secondary)' }}>
              <Loader2 size={24} className="animate-spin" style={{ display:'inline' }} />
              <p style={{ marginTop:12 }}>Cargando resultados...</p>
            </div>
          ) : (
            <table>
              <thead>
                <tr>
                  <th>Municipio</th>
                  <th>Provincia</th>
                  <th style={{ textAlign:'center' }}>Mesas</th>
                  <th style={{ textAlign:'right', color:'#f5c518' }}>JACHAJAKISA</th>
                  <th style={{ textAlign:'right', color:'#e63946' }}>PATRIA-ORURO</th>
                  <th style={{ textAlign:'right' }}>Blancos</th>
                  <th style={{ textAlign:'right' }}>Nulos</th>
                  <th>Tendencia</th>
                </tr>
              </thead>
              <tbody>
                {filtered.length === 0 ? (
                  <tr>
                    <td colSpan={8} style={{ textAlign:'center', padding:32, color:'var(--text-secondary)' }}>
                      No hay resultados cargados todavía.
                    </td>
                  </tr>
                ) : filtered.map(r => {
                  const validos = r.total_jachajakisa + r.total_patria
                  const pj = validos > 0 ? ((r.total_jachajakisa/validos)*100).toFixed(1) : '0.0'
                  const pp = validos > 0 ? ((r.total_patria/validos)*100).toFixed(1) : '0.0'
                  const cobertura = r.total_mesas > 0 ? Math.round((r.mesas_reportadas/r.total_mesas)*100) : 0
                  const ganador = r.total_jachajakisa > r.total_patria ? 'jach' : r.total_patria > r.total_jachajakisa ? 'patria' : 'empate'
                  return (
                    <tr key={r.municipio_id}>
                      <td>
                        <div style={{ fontWeight:600 }}>{r.municipio}</div>
                        <div style={{ fontSize:11, color:'var(--text-secondary)' }}>
                          {r.mesas_reportadas === 0
                            ? <span style={{ color:'#8899bb' }}>Sin reportes</span>
                            : r.mesas_pendientes === 0
                              ? <span style={{ color:'var(--green)' }}>✓ Completo</span>
                              : <span style={{ color:'var(--gold)' }}>{r.mesas_pendientes} pendientes</span>
                          }
                        </div>
                      </td>
                      <td style={{ color:'var(--text-secondary)', fontSize:13 }}>{r.provincia}</td>
                      <td style={{ textAlign:'center' }}>
                        <div style={{ display:'flex', alignItems:'center', gap:6, justifyContent:'center' }}>
                          <div className="progress-bar" style={{ width:50, height:5 }}>
                            <div className="progress-bar-fill" style={{ width:`${cobertura}%`, background:'var(--green)' }} />
                          </div>
                          <span style={{ fontSize:12 }}>{r.mesas_reportadas}/{r.total_mesas}</span>
                        </div>
                      </td>
                      <td style={{ textAlign:'right' }}>
                        <div style={{ fontWeight:700, color: ganador==='jach' ? '#f5c518' : 'var(--text-primary)' }}>
                          {r.total_jachajakisa.toLocaleString()}
                        </div>
                        <div style={{ fontSize:11, color:'#f5c518' }}>{pj}%</div>
                      </td>
                      <td style={{ textAlign:'right' }}>
                        <div style={{ fontWeight:700, color: ganador==='patria' ? '#e63946' : 'var(--text-primary)' }}>
                          {r.total_patria.toLocaleString()}
                        </div>
                        <div style={{ fontSize:11, color:'#e63946' }}>{pp}%</div>
                      </td>
                      <td style={{ textAlign:'right', color:'var(--text-secondary)', fontSize:13 }}>{r.total_blancos.toLocaleString()}</td>
                      <td style={{ textAlign:'right', color:'var(--text-secondary)', fontSize:13 }}>{r.total_nulos.toLocaleString()}</td>
                      <td>
                        {validos === 0
                          ? <span className="badge badge-gray">Sin datos</span>
                          : ganador === 'jach'
                            ? <span className="badge badge-yellow">▲ JACHAJAKISA</span>
                            : ganador === 'patria'
                              ? <span className="badge badge-red">▲ PATRIA</span>
                              : <span className="badge badge-gray">Empate</span>
                        }
                      </td>
                    </tr>
                  )
                })}
              </tbody>
            </table>
          )}
        </div>
      </div>
    </div>
  )
}