'use client'
import { useEffect, useState, useCallback, useRef } from 'react'
import dynamic from 'next/dynamic'
import { appCache, supabase } from '@/lib/supabase'
import {
  MapPin, Search, Filter, Loader2,
  Edit2, X, CheckCircle, Navigation,
  ChevronRight, Map as MapIcon, Save, Globe, Vote
} from 'lucide-react'

type Recinto = {
  id: number
  nombre: string
  direccion: string
  lat: number | null
  lon: number | null
  zona_id: number
  municipio_id: number
  municipio: string
  provincia: string
  distrito: string | null
  total_mesas: number
  mesas_reportadas: number
}

// Carga dinámica del selector de ubicación para evitar errores de SSR y hooks
const LocationPicker = dynamic(() => import('./LocationPicker'), { 
  ssr: false,
  loading: () => <div style={{ height: 250, background: 'var(--bg-secondary)', display: 'flex', alignItems: 'center', justifyContent: 'center', borderRadius: 8 }}>
    <Loader2 className="animate-spin" />
  </div>
})

// El CACHE ahora es global en lib/supabase.ts

export default function RecintosPage() {
  const [recintos, setRecintos] = useState<Recinto[]>(appCache.recintos || [])
  const [loading, setLoading] = useState(!appCache.recintos)
  const [search, setSearch] = useState('')
  const [filterProvincia, setFilterProvincia] = useState('')
  const [filterMunicipio, setFilterMunicipio] = useState('')
  const [provincias, setProvincias] = useState<string[]>([])
  const [municipios, setMunicipios] = useState<string[]>([])
  const [selected, setSelected] = useState<Recinto | null>(null)
  const [preview, setPreview] = useState<Recinto | null>(null)
  const [viewMode, setViewMode] = useState<'gps' | 'reports'>('gps')
  const [filterOnlyReported, setFilterOnlyReported] = useState(false)
  const [mesas, setMesas] = useState<any[]>([])
  const [loadingMesas, setLoadingMesas] = useState(false)
  const [editMode, setEditMode] = useState(false)
  const [saving, setSaving] = useState(false)
  const [successMsg, setSuccessMsg] = useState('')
  
  const [form, setForm] = useState({
    lat: '',
    lon: ''
  })

  const fetchRecintos = useCallback(async () => {
    if (!appCache.recintos) setLoading(true)
    // Query manual joining related tables
    const { data: rows, error } = await supabase
      .from('recintos')
      .select(`
        id, nombre, direccion, lat, lon, zona_id, distrito,
        zonas (
          nombre,
          municipios (
            id, nombre,
            provincias (nombre)
          )
        ),
        mesas (
          id,
          resultados_mesa ( id )
        )
      `)
      .order('nombre')

    if (error) console.error(error)
    
    // Flatten data
    const flattened: Recinto[] = (rows ?? []).map((r: any) => ({
      id: r.id,
      nombre: r.nombre,
      direccion: r.direccion,
      lat: r.lat,
      lon: r.lon,
      zona_id: r.zona_id,
      zona: r.zonas?.nombre,
      municipio_id: r.zonas?.municipios?.id,
      municipio: r.zonas?.municipios?.nombre,
      provincia: r.zonas?.municipios?.provincias?.nombre,
      distrito: r.distrito,
      total_mesas: r.mesas?.length || 0,
      mesas_reportadas: r.mesas?.filter((m: any) => m.resultados_mesa?.length > 0 || m.resultados_mesa?.id).length || 0
    }))

    setRecintos(flattened)
    appCache.recintos = flattened
    
    // Get unique provincias and municipios for filters
    const uniqueProvs: string[] = Array.from(new Set(flattened.map(i => i.provincia))).filter(Boolean).sort()
    const uniqueMunis: string[] = Array.from(new Set(flattened.map(i => i.municipio))).filter(Boolean).sort()
    setProvincias(uniqueProvs)
    setMunicipios(uniqueMunis)
    
    setLoading(false)
  }, [])

  useEffect(() => { fetchRecintos() }, [fetchRecintos])

  // Carga las mesas para el recinto seleccionado
  const fetchMesasByRecinto = useCallback(async (recintoId: number) => {
    setLoadingMesas(true)
    const { data, error } = await supabase
      .from('mesas')
      .select(`
        id, numero, orden,
        resultados_mesa ( id, estado, total_votos, acta_url )
      `)
      .eq('recinto_id', recintoId)
      .order('numero')
    
    if (error) console.error(error)
    setMesas(data || [])
    setLoadingMesas(false)
  }, [])

  useEffect(() => {
    if (preview) fetchMesasByRecinto(preview.id)
  }, [preview, fetchMesasByRecinto])

  const openEdit = (r: Recinto) => {
    setSelected(r)
    setForm({
      lat: r.lat?.toString() ?? '',
      lon: r.lon?.toString() ?? ''
    })
    setEditMode(true)
  }

  const handleSave = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!selected) return
    setSaving(true)
    
    const { error } = await supabase
      .from('recintos')
      .update({
        lat: form.lat ? parseFloat(form.lat) : null,
        lon: form.lon ? parseFloat(form.lon) : null
      })
      .eq('id', selected.id)

    if (error) {
      alert(error.message)
    } else {
      setSuccessMsg('Coordenadas actualizadas')
      setEditMode(false)
      fetchRecintos()
      setTimeout(() => setSuccessMsg(''), 3000)
    }
    setSaving(false)
  }

  const filtered = recintos.filter(r => {
    if (search && !r.nombre.toLowerCase().includes(search.toLowerCase()) && !r.municipio.toLowerCase().includes(search.toLowerCase())) return false
    if (filterProvincia && r.provincia !== filterProvincia) return false
    if (filterMunicipio && r.municipio !== filterMunicipio) return false
    if (filterOnlyReported && r.mesas_reportadas === 0) return false
    return true
  })

  return (
    <div style={{ width: '100%', padding: '0 10px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24 }}>
        <div>
          <h1 style={{ fontSize: 22, fontWeight: 800, marginBottom: 6 }}>
            {viewMode === 'gps' ? <MapPin size={22} style={{ display:'inline', verticalAlign:'middle', marginRight:8 }} /> : <Vote size={22} style={{ display:'inline', verticalAlign:'middle', marginRight:8 }} />}
            {viewMode === 'gps' ? 'Gestión de Recintos (GPS)' : 'Monitoreo de Reportes'}
          </h1>
          <p style={{ fontSize: 14, color: 'var(--text-secondary)' }}>
            {viewMode === 'gps' 
              ? `Configura la ubicación exacta de los ${recintos.length} recintos de Oruro.`
              : 'Seguimiento en tiempo real del progreso de envío de datos por recinto.'}
          </p>
        </div>
        <div className="card" style={{ padding: 4, display: 'flex', gap: 4, background: 'var(--bg-secondary)' }}>
          <button 
            className={`btn ${viewMode === 'gps' ? 'btn-gold' : 'btn-ghost'}`} 
            style={{ fontSize: 12, padding: '6px 12px' }}
            onClick={() => setViewMode('gps')}
          >
            📍 Mapa/GPS
          </button>
          <button 
            className={`btn ${viewMode === 'reports' ? 'btn-gold' : 'btn-ghost'}`} 
            style={{ fontSize: 12, padding: '6px 12px' }}
            onClick={() => setViewMode('reports')}
          >
            📊 Reportes (Mesas)
          </button>
        </div>
      </div>

      {successMsg && (
        <div style={{ background:'rgba(46,204,113,0.1)', border:'1px solid rgba(46,204,113,0.3)', borderRadius:8, padding:'12px 16px', marginBottom:16, fontSize:13, color:'var(--green)' }}>
          ✅ {successMsg}
        </div>
      )}

      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0, 1fr) 550px', gap: 24, alignItems: 'flex-start' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          {/* Filtros */}
          <div className="card" style={{ padding: '14px 16px' }}>
            <div style={{ position: 'relative' }}>
              <Search size={16} style={{ position:'absolute', left:12, top:'50%', transform:'translateY(-50%)', color:'var(--text-secondary)' }} />
              <input className="input" style={{ paddingLeft: 38 }} placeholder="Buscar recinto por nombre..." value={search} onChange={e => setSearch(e.target.value)} />
            </div>
          </div>

          {/* Tabla */}
          <div className="card" style={{ padding: 0 }}>
            <div className="table-container">
              {loading ? (
                <div style={{ padding: 40, textAlign:'center', color:'var(--text-secondary)' }}>
                  <Loader2 size={24} className="animate-spin" style={{ display:'inline' }} />
                  <p style={{ marginTop: 12 }}>Cargando datos geográficos...</p>
                </div>
              ) : (
                <table>
                  <thead>
                    <tr>
                      <th>Recinto</th>
                      <th>Distrito</th>
                      <th>Ubicación</th>
                      <th>{viewMode === 'gps' ? 'Estado GPS' : 'Avance Mesas'}</th>
                      <th style={{ textAlign:'right' }}>Acciones</th>
                    </tr>
                  </thead>
                  <tbody>
                    {filtered.map((r) => (
                      <tr 
                        key={r.id} 
                        onClick={() => setPreview(r)}
                        style={{ 
                          cursor: 'pointer',
                          background: preview?.id === r.id ? 'rgba(245,197,24,0.05)' : 'transparent',
                          borderLeft: preview?.id === r.id ? '3px solid var(--gold)' : '3px solid transparent'
                        }}
                      >
                        <td>
                          <div style={{ fontWeight:600 }}>{r.nombre}</div>
                          <div style={{ fontSize:11, color:'var(--text-secondary)' }}>Dir: {r.direccion || 'No especificada'}</div>
                        </td>
                        <td>
                          {r.distrito ? (
                            <span className="badge badge-blue" style={{ fontSize: 10 }}>{r.distrito}</span>
                          ) : (
                            <span style={{ fontSize: 11, color: 'var(--text-secondary)' }}>N/A</span>
                          )}
                        </td>
                        <td>
                          <div style={{ fontSize:13 }}>{r.municipio}</div>
                          <div style={{ fontSize:11, color:'var(--text-secondary)' }}>{r.provincia}</div>
                        </td>
                        <td>
                          {viewMode === 'gps' ? (
                            r.lat && r.lon ? (
                              <span className="badge badge-green" style={{ fontSize: 10 }}>✓ Localizado</span>
                            ) : (
                              <span className="badge badge-gray" style={{ fontSize: 10 }}>Pendiente</span>
                            )
                          ) : (
                            <div style={{ display:'flex', alignItems:'center', gap:8 }}>
                               <div style={{ flex: 1, height: 6, background: 'var(--bg-secondary)', borderRadius: 10, overflow:'hidden', minWidth: 60 }}>
                                  <div style={{ height: '100%', background: r.mesas_reportadas === r.total_mesas ? 'var(--green)' : 'var(--gold)', width: `${(r.mesas_reportadas / (r.total_mesas || 1)) * 100}%` }} />
                               </div>
                               <span style={{ fontSize: 12, fontWeight: 700 }}>{r.mesas_reportadas}/{r.total_mesas}</span>
                            </div>
                          )}
                        </td>
                        <td style={{ textAlign:'right' }}>
                          <button 
                            className="btn btn-outline" 
                            style={{ padding:'4px 8px', fontSize: 12 }} 
                            onClick={(e) => { e.stopPropagation(); openEdit(r); }}
                          >
                            <Edit2 size={12} />
                          </button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              )}
            </div>
          </div>
        </div>

        {/* Panel Vista Previa (Derecha) */}
        <div style={{ position: 'sticky', top: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
          {/* Geofilters bar above Map */}
          <div className="card" style={{ padding: '10px 12px' }}>
            <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
              <button 
                className={`btn ${filterMunicipio === 'Oruro' ? 'btn-gold' : 'btn-outline'}`}
                style={{ fontSize: 10, padding: '6px 10px', whiteSpace: 'nowrap' }}
                onClick={() => setFilterMunicipio(filterMunicipio === 'Oruro' ? '' : 'Oruro')}
              >
                🌆 Capital Oruro
              </button>

              <select className="input" style={{ width: 125, fontSize: 12, padding: '6px 10px' }} value={filterProvincia} onChange={e => { setFilterProvincia(e.target.value); setFilterMunicipio(''); }}>
                <option value="">Provincia</option>
                {provincias.map(p => <option key={p} value={p}>{p}</option>)}
              </select>

              <select className="input" style={{ width: 125, fontSize: 12, padding: '6px 10px' }} value={filterMunicipio} onChange={e => setFilterMunicipio(e.target.value)}>
                <option value="">Municipio</option>
                {municipios
                  .filter(m => !filterProvincia || recintos.find(r => r.municipio === m)?.provincia === filterProvincia)
                  .map(m => <option key={m} value={m}>{m}</option>)}
              </select>

              {/* Reset filter */}
              {(filterProvincia || filterMunicipio || search || filterOnlyReported) && (
                <button 
                  className="btn btn-outline" 
                  style={{ minWidth: 0, padding: 6, borderColor: 'var(--red)' }} 
                  onClick={() => { setSearch(''); setFilterProvincia(''); setFilterMunicipio(''); setFilterOnlyReported(false); }}
                >
                  <X size={14} className="text-red" />
                </button>
              )}
            </div>
            {viewMode === 'reports' && (
              <div style={{ marginTop: 8, display: 'flex', alignItems: 'center', gap: 6 }}>
                <input 
                  type="checkbox" 
                  id="onlyReported" 
                  checked={filterOnlyReported} 
                  onChange={e => setFilterOnlyReported(e.target.checked)} 
                />
                <label htmlFor="onlyReported" style={{ fontSize: 11, cursor: 'pointer' }}>Mostrar solo reportados</label>
              </div>
            )}
          </div>

          <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
            <div style={{ padding: '12px 16px', borderBottom: '1px solid var(--border)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <h3 style={{ fontSize: 14, fontWeight: 700, display: 'flex', alignItems: 'center', gap: 8 }}>
                {viewMode === 'gps' ? <MapIcon size={16} className="text-gold" /> : <ChevronRight size={16} className="text-gold" />}
                {viewMode === 'gps' ? 'Vista Previa GPS' : 'Detalle de Mesas'}
              </h3>
              {viewMode === 'gps' && preview && preview.lat && (
                <div style={{ display: 'flex', gap: 6 }}>
                  <a 
                    href={`https://www.google.com/maps/search/?api=1&query=${preview.lat},${preview.lon}`}
                    target="_blank" 
                    rel="noopener noreferrer"
                    className="btn btn-outline"
                    title="Ver en Google Maps"
                    style={{ padding: '4px 8px', fontSize: 11, minWidth: 0, height: 28 }}
                  >
                    <Globe size={13} />
                  </a>
                  <a 
                    href={`https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=${preview.lat},${preview.lon}`}
                    target="_blank" 
                    rel="noopener noreferrer"
                    className="btn btn-outline"
                    title="Ver Street View"
                    style={{ padding: '4px 8px', fontSize: 11, minWidth: 0, height: 28 }}
                  >
                    <Navigation size={13} />
                  </a>
                </div>
              )}
            </div>
            
            {viewMode === 'gps' ? (
              <div style={{ height: 400, background: 'var(--bg-secondary)' }}>
                {preview && preview.lat && preview.lon ? (
                  <LocationPicker 
                    lat={preview.lat} 
                    lon={preview.lon} 
                    onChange={() => {}} // Read-only view
                  />
                ) : (
                  <div style={{ height: '100%', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', color: 'var(--text-secondary)', padding: 40, textAlign: 'center' }}>
                    <Navigation size={48} style={{ opacity: 0.2, marginBottom: 16 }} />
                    <p style={{ fontSize: 13 }}>{preview ? 'Este recinto aún no tiene coordenadas GPS.' : 'Selecciona un recinto para ver su ubicación.'}</p>
                  </div>
                )}
              </div>
            ) : (
              <div style={{ minHeight: 100, maxHeight: 450, overflowY: 'auto' }}>
                {loadingMesas ? (
                   <div style={{ padding: 40, textAlign:'center' }}><Loader2 className="animate-spin" style={{ display:'inline' }} /></div>
                ) : !preview ? (
                   <div style={{ padding: 40, textAlign:'center', color:'var(--text-secondary)' }}>Selecciona un recinto para ver sus mesas.</div>
                ) : mesas.length === 0 ? (
                   <div style={{ padding: 40, textAlign:'center', color:'var(--text-secondary)' }}>No se encontraron mesas registradas.</div>
                ) : (
                  <div style={{ padding: 12 }}>
                    {mesas.map(m => (
                      <div key={m.id} style={{ padding: '8px 12px', borderBottom: '1px solid var(--border)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                        <div style={{ display:'flex', alignItems:'center', gap:10 }}>
                           <span style={{ fontSize: 14, fontWeight: 700 }}>Mesa {m.numero}</span>
                           <span style={{ fontSize: 10, color: 'var(--text-secondary)' }}>ORDEN: {m.orden}</span>
                        </div>
                        <div>
                           {m.resultados_mesa?.length > 0 || m.resultados_mesa?.id ? (
                             <span className="badge badge-green" style={{ fontSize: 10 }}>✅ Reportada</span>
                           ) : (
                             <span className="badge badge-gray" style={{ fontSize: 10, opacity: 0.6 }}>⏳ Pendiente</span>
                           )}
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            )}

            {preview && (
              <div style={{ padding: 20 }}>
                <div style={{ marginBottom: 16 }}>
                  <label style={{ fontSize: 10, textTransform: 'uppercase', letterSpacing: 1, color: 'var(--text-secondary)', fontWeight: 700 }}>Recinto Electoral</label>
                  <div style={{ fontSize: 16, fontWeight: 800, color: 'var(--gold)' }}>{preview.nombre}</div>
                </div>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 16, marginBottom: 16 }}>
                  <div>
                    <label style={{ fontSize: 10, textTransform: 'uppercase', color: 'var(--text-secondary)' }}>Latitud</label>
                    <div style={{ fontFamily: 'monospace', fontSize: 13 }}>{preview.lat?.toFixed(6) || '--'}</div>
                  </div>
                  <div>
                    <label style={{ fontSize: 10, textTransform: 'uppercase', color: 'var(--text-secondary)' }}>Longitud</label>
                    <div style={{ fontFamily: 'monospace', fontSize: 13 }}>{preview.lon?.toFixed(6) || '--'}</div>
                  </div>
                </div>

                <div style={{ fontSize: 13, padding: 12, background: 'rgba(255,255,255,0.03)', borderRadius: 8, border: '1px solid var(--border)', marginBottom: 16 }}>
                  <div style={{ display: 'flex', gap: 8, marginBottom: 4 }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Distrito:</span>
                    <span style={{ fontWeight: 600, color: 'var(--blue)' }}>{preview.distrito || '--'}</span>
                  </div>
                  <div style={{ display: 'flex', gap: 8, marginBottom: 4 }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Municipio:</span>
                    <span style={{ fontWeight: 600 }}>{preview.municipio}</span>
                  </div>
                  <div style={{ display: 'flex', gap: 8 }}>
                    <span style={{ color: 'var(--text-secondary)' }}>Dirección:</span>
                    <span style={{ fontWeight: 500 }}>{preview.direccion || 'No registrada'}</span>
                  </div>
                </div>


                {!preview.lat && (
                  <button 
                    className="btn btn-gold" 
                    style={{ width: '100%', marginTop: 20, justifyContent: 'center' }}
                    onClick={() => openEdit(preview)}
                  >
                    <Navigation size={16} /> Localizar Ahora
                  </button>
                )}
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Modal Edición GPS */}
      {editMode && selected && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setEditMode(false)}>
          <div className="modal" style={{ maxWidth: 450 }}>
            <div className="modal-header">
              <div>
                <h2 style={{ fontSize: 18, fontWeight: 700 }}>Editar Coordenadas</h2>
                <p style={{ fontSize: 13, color:'var(--text-secondary)' }}>{selected.nombre} — {selected.municipio}</p>
              </div>
              <button onClick={() => setEditMode(false)} style={{ background:'none', border:'none', cursor:'pointer', color:'var(--text-secondary)' }}>
                <X size={20} />
              </button>
            </div>

            <form onSubmit={handleSave}>
              <div style={{ display:'grid', gap:16, marginTop:8 }}>
                <div className="form-group">
                  <label className="label">Ubicación en el Mapa (Haz clic para marcar)</label>
                  <div style={{ height: 250, borderRadius: 8, overflow: 'hidden', border: '1px solid var(--border)', marginBottom: 8 }}>
                    <LocationPicker 
                      lat={form.lat ? parseFloat(form.lat) : null}
                      lon={form.lon ? parseFloat(form.lon) : null}
                      onChange={(lat, lon) => setForm({ ...form, lat: lat.toFixed(6), lon: lon.toFixed(6) })}
                    />
                  </div>
                </div>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                  <div className="form-group">
                    <label className="label">Latitud</label>
                    <input
                      type="text"
                      className="input"
                      value={form.lat}
                      onChange={e => setForm({...form, lat: e.target.value})}
                      placeholder="-17.9647"
                    />
                  </div>
                  <div className="form-group">
                    <label className="label">Longitud</label>
                    <input
                      type="text"
                      className="input"
                      value={form.lon}
                      onChange={e => setForm({...form, lon: e.target.value})}
                      placeholder="-67.1102"
                    />
                  </div>
                </div>
                
                <div style={{ background:'var(--bg-secondary)', padding:12, borderRadius:8, fontSize:12, color:'var(--text-secondary)' }}>
                  <Navigation size={14} style={{ display:'inline', marginRight:6 }} />
                  Tip: Puedes obtener estas coordenadas desde Google Maps haciendo clic derecho sobre el lugar.
                </div>
              </div>

              <div style={{ display:'flex', gap:12, marginTop:24, justifyContent:'flex-end' }}>
                <button type="button" className="btn btn-outline" onClick={() => setEditMode(false)}>Cancelar</button>
                <button type="submit" className="btn btn-gold" disabled={saving}>
                  {saving ? <Loader2 size={16} className="animate-spin" /> : <Save size={16} />}
                  {saving ? 'Guardando...' : 'Guardar GPS'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
