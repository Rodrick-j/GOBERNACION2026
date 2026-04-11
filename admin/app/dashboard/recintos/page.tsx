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

export default function RecintosPage() {
  const [recintos, setRecintos] = useState<Recinto[]>(appCache.recintos || [])
  const [loading, setLoading] = useState(!appCache.recintos)
  const [search, setSearch] = useState('')
  const [filterProvincia, setFilterProvincia] = useState('')
  const [filterMunicipio, setFilterMunicipio] = useState('')
  const [filterDistrito, setFilterDistrito] = useState('')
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
    lon: '',
    distrito: ''
  })

  const fetchRecintos = useCallback(async () => {
    if (!appCache.recintos) setLoading(true)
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
    
    const uniqueProvs: string[] = Array.from(new Set(flattened.map(i => i.provincia))).filter(Boolean).sort()
    const uniqueMunis: string[] = Array.from(new Set(flattened.map(i => i.municipio))).filter(Boolean).sort()
    setProvincias(uniqueProvs)
    setMunicipios(uniqueMunis)
    
    setLoading(false)
  }, [])

  useEffect(() => { fetchRecintos() }, [fetchRecintos])

  const fetchMesasByRecinto = useCallback(async (recintoId: number) => {
    setLoadingMesas(true)
    const { data, error } = await supabase
      .from('mesas')
      .select(`
        id, numero,
        resultados_mesa(votos_jachajakisa, votos_patria)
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
      lon: r.lon?.toString() ?? '',
      distrito: r.distrito ?? ''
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
        lon: form.lon ? parseFloat(form.lon) : null,
        distrito: form.distrito || null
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
    if (search) {
      const s = search.toLowerCase()
      if (
        !r.nombre.toLowerCase().includes(s) && 
        !r.municipio.toLowerCase().includes(s) &&
        !r.distrito?.toLowerCase().includes(s)
      ) return false
    }
    if (filterProvincia && r.provincia !== filterProvincia) return false
    if (filterMunicipio && r.municipio !== filterMunicipio) return false
    if (filterDistrito && r.distrito !== filterDistrito) return false
    if (filterOnlyReported && r.mesas_reportadas === 0) return false
    return true
  })

  return (
    <div className="w-full space-y-6">
      {/* Header Responsivo */}
      <div className="flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
        <div>
          <h1 className="text-xl md:text-2xl font-black mb-1 flex items-center gap-2 uppercase tracking-tighter">
            {viewMode === 'gps' ? <MapPin size={24} className="text-red-700" /> : <Vote size={24} className="text-red-700" />}
            {viewMode === 'gps' ? 'Gestión de Recintos (GPS)' : 'Monitoreo de Reportes'}
          </h1>
          <p className="text-sm text-slate-500 font-medium max-w-xl">
            {viewMode === 'gps' 
              ? `Configura la ubicación exacta de los ${recintos.length} recintos de Oruro.`
              : 'Seguimiento en tiempo real del progreso de envío de datos por recinto.'}
          </p>
        </div>
        
        <div className="card p-1.5 flex gap-1 bg-slate-50 self-end md:self-auto border-2">
          <button 
            className={`btn px-4 py-2 text-xs font-black uppercase tracking-widest ${viewMode === 'gps' ? 'btn-gold shadow-sm' : 'btn-ghost opacity-60'}`}
            onClick={() => setViewMode('gps')}
          >
            📍 GPS
          </button>
          <button 
            className={`btn px-4 py-2 text-xs font-black uppercase tracking-widest ${viewMode === 'reports' ? 'btn-gold shadow-sm' : 'btn-ghost opacity-60'}`}
            onClick={() => setViewMode('reports')}
          >
            📊 REPORTES
          </button>
        </div>
      </div>

      {successMsg && (
        <div className="bg-green-50 border-2 border-green-200 rounded-2xl p-4 text-sm font-bold text-green-700 animate-in fade-in slide-in-from-top-2 duration-300">
          ✅ {successMsg}
        </div>
      )}

      {/* Grid Principal Responsivo */}
      <div className="grid grid-cols-1 lg:grid-cols-[1fr_400px] gap-6 items-start">
        <div className="flex flex-col gap-4 order-2 lg:order-1">
          {/* Barra de Búsqueda */}
          <div className="card p-3 shadow-none">
            <div className="relative">
              <Search size={16} className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400" />
              <input 
                className="input pl-11 py-3 text-sm font-bold" 
                placeholder="Buscar recinto por nombre..." 
                value={search} 
                onChange={e => setSearch(e.target.value)} 
              />
            </div>
          </div>

          {/* Tabla de Resultados */}
          <div className="card p-0 overflow-hidden shadow-sm">
            <div className="table-container">
              {loading ? (
                <div className="p-20 text-center text-slate-400">
                  <Loader2 size={32} className="animate-spin inline-block mb-4" />
                  <p className="text-sm font-bold uppercase tracking-widest">Cargando datos...</p>
                </div>
              ) : (
                <table className="min-w-[600px] sm:min-w-0">
                  <thead>
                    <tr>
                      <th className="py-4 px-6 text-[10px] font-black uppercase tracking-[0.2em]">Recinto</th>
                      <th className="hidden sm:table-cell py-4 px-6 text-[10px] font-black uppercase tracking-[0.2em]">Ubicación</th>
                      <th className="py-4 px-6 text-[10px] font-black uppercase tracking-[0.2em]">{viewMode === 'gps' ? 'Estado' : 'Reporte'}</th>
                      <th className="py-4 px-6 text-right text-[10px] font-black uppercase tracking-[0.2em]">Acción</th>
                    </tr>
                  </thead>
                  <tbody>
                    {filtered.map((r) => (
                      <tr 
                        key={r.id} 
                        onClick={() => setPreview(r)}
                        className={`cursor-pointer transition-all ${preview?.id === r.id ? 'bg-yellow-50/50 border-l-4 border-l-yellow-500' : 'border-l-4 border-l-transparent'}`}
                      >
                        <td className="py-4 px-6">
                          <div className="font-extrabold text-sm text-slate-900 leading-tight mb-0.5">{r.nombre}</div>
                          <div className="text-[10px] text-slate-400 font-bold uppercase tracking-tight">
                            {r.provincia} · {r.municipio}
                          </div>
                        </td>
                        <td className="hidden sm:table-cell py-4 px-6">
                          <div className="text-xs font-bold text-slate-600">{r.direccion || 'N/R'}</div>
                          {r.distrito && <div className="text-[9px] font-black text-blue-600 mt-1">DISTRITO: {r.distrito}</div>}
                        </td>
                        <td className="py-4 px-6">
                          {viewMode === 'gps' ? (
                            r.lat && r.lon ? (
                              <span className="badge badge-green text-[9px] font-black uppercase">Localizado</span>
                            ) : (
                              <span className="badge badge-gray text-[9px] font-black uppercase opacity-40">Pendiente</span>
                            )
                          ) : (
                            <div className="flex items-center gap-3">
                               <div className="flex-1 min-w-[50px] h-2 bg-slate-100 rounded-full overflow-hidden">
                                  <div className={`h-full transition-all duration-700 ${r.mesas_reportadas === r.total_mesas ? 'bg-green-500' : 'bg-yellow-500'}`} style={{ width: `${(r.mesas_reportadas / (r.total_mesas || 1)) * 100}%` }} />
                               </div>
                               <span className="text-[11px] font-black text-slate-700">{r.mesas_reportadas}/{r.total_mesas}</span>
                            </div>
                          )}
                        </td>
                        <td className="py-4 px-6 text-right">
                          <button 
                            className="btn btn-outline p-2 hover:bg-slate-50" 
                            onClick={(e) => { e.stopPropagation(); openEdit(r); }}
                          >
                            <Edit2 size={14} className="text-slate-400" />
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

        {/* Panel Vista Previa (STACKED on mobile, STICKY on desktop) */}
        <div className="flex flex-col gap-6 order-1 lg:order-2 lg:sticky lg:top-8">
          {/* Geofiltros Rápidos */}
          <div className="card p-4 space-y-4 shadow-sm border-2 border-yellow-200 bg-yellow-50/20">
            <h4 className="text-[10px] font-black text-yellow-700 uppercase tracking-[0.2em] mb-2 flex items-center gap-2">
              <Filter size={12} /> Filtros de Territorio
            </h4>
            <div className="flex flex-wrap gap-2">
              <button 
                className={`btn text-[10px] font-black uppercase py-2 px-4 transition-all ${filterMunicipio === 'Oruro' ? 'btn-gold' : 'btn-outline shadow-sm bg-white'}`}
                onClick={() => setFilterMunicipio(filterMunicipio === 'Oruro' ? '' : 'Oruro')}
              >
                🌆 Capital Oruro
              </button>

              <select className="input flex-1 min-w-[120px] text-xs font-bold h-9 py-0" value={filterProvincia} onChange={e => { setFilterProvincia(e.target.value); setFilterMunicipio(''); }}>
                <option value="">PROVINCIA</option>
                {provincias.map(p => <option key={p} value={p}>{p}</option>)}
              </select>

              <select className="input flex-1 min-w-[120px] text-xs font-bold h-9 py-0" value={filterMunicipio} onChange={e => { setFilterMunicipio(e.target.value); setFilterDistrito(''); }}>
                <option value="">MUNICIPIO</option>
                {municipios
                  .filter(m => !filterProvincia || recintos.find(r => r.municipio === m)?.provincia === filterProvincia)
                  .map(m => <option key={m} value={m}>{m}</option>)}
              </select>

              {filterMunicipio === 'Oruro' && (
                <select 
                  className="input flex-1 min-w-[120px] text-xs font-black text-blue-600 h-9 py-0 bg-blue-50/50 border-blue-200" 
                  value={filterDistrito} 
                  onChange={e => setFilterDistrito(e.target.value)}
                >
                  <option value="">DISTRITO (TOL)</option>
                  <option value="DISTRITO 1">D1</option>
                  <option value="DISTRITO 2">D2</option>
                  <option value="DISTRITO 3">D3</option>
                  <option value="DISTRITO 4">D4</option>
                  <option value="DISTRITO 5">D5</option>
                </select>
              )}

              {(filterProvincia || filterMunicipio || filterDistrito || search || filterOnlyReported) && (
                <button 
                  className="btn btn-red p-2 min-w-0" 
                  onClick={() => { setSearch(''); setFilterProvincia(''); setFilterMunicipio(''); setFilterDistrito(''); setFilterOnlyReported(false); }}
                  title="Limpiar filtros"
                >
                  <X size={16} />
                </button>
              )}
            </div>
            {viewMode === 'reports' && (
              <div className="flex items-center gap-3 pt-2">
                <input 
                  type="checkbox" 
                  id="onlyReported" 
                  checked={filterOnlyReported} 
                  onChange={e => setFilterOnlyReported(e.target.checked)} 
                  className="w-4 h-4 accent-red-700"
                />
                <label htmlFor="onlyReported" className="text-[10px] font-black uppercase text-slate-500 cursor-pointer select-none">Solo mesas reportadas</label>
              </div>
            )}
          </div>

          {/* Tarjeta de Detalle / Mapa */}
          <div className="card p-0 overflow-hidden shadow-2xl border-none">
            <div className="p-4 bg-slate-900 text-white flex justify-between items-center">
              <h3 className="text-xs font-black uppercase tracking-widest flex items-center gap-2">
                {viewMode === 'gps' ? <MapIcon size={14} className="text-yellow-400" /> : <Vote size={14} className="text-yellow-400" />}
                {viewMode === 'gps' ? 'Posición GPS' : 'Avance de Mesas'}
              </h3>
              {preview && preview.lat && preview.lon && (
                <div className="flex gap-2">
                  <a 
                    href={`https://www.google.com/maps/search/?api=1&query=${preview.lat},${preview.lon}`}
                    target="_blank" 
                    rel="noopener noreferrer"
                    className="bg-white/20 p-2.5 rounded-xl hover:bg-white/30 transition-all shadow-sm"
                    title="Ver en Google Maps"
                  >
                    <Globe size={18} className="text-yellow-400" />
                  </a>
                  <a 
                    href={`https://www.google.com/maps/@?api=1&map_action=pano&viewpoint=${preview.lat},${preview.lon}`}
                    target="_blank" 
                    rel="noopener noreferrer"
                    className="bg-white/20 p-2.5 rounded-xl hover:bg-white/30 transition-all shadow-sm"
                    title="Ver Street View"
                  >
                    <Navigation size={18} className="text-yellow-400" />
                  </a>
                </div>
              )}
            </div>
            
            <div className="bg-slate-50 border-b border-slate-100">
              {viewMode === 'gps' ? (
                <div className="h-[250px] sm:h-[300px]">
                  {preview && preview.lat && preview.lon ? (
                    <LocationPicker 
                      lat={preview.lat} 
                      lon={preview.lon} 
                      onChange={() => {}} // Read-only
                    />
                  ) : (
                    <div className="h-full flex flex-col items-center justify-center text-slate-400 px-10 text-center gap-3">
                      <Navigation size={40} className="opacity-20" />
                      <p className="text-xs font-bold leading-tight uppercase tracking-tight">
                        {preview ? 'No hay coordenadas guardadas para este recinto.' : 'Selecciona un recinto de la lista.'}
                      </p>
                    </div>
                  )}
                </div>
              ) : (
                <div className="min-h-[100px] max-h-[350px] overflow-y-auto">
                  {loadingMesas ? (
                    <div className="p-10 text-center"><Loader2 className="animate-spin inline-block text-slate-300" /></div>
                  ) : !preview ? (
                    <div className="p-10 text-center text-xs font-bold text-slate-400 uppercase tracking-widest opacity-40">Selecciona un recinto</div>
                  ) : mesas.length === 0 ? (
                    <div className="p-10 text-center text-xs font-bold text-slate-400 uppercase tracking-widest opacity-40">Sin mesas registradas</div>
                  ) : (
                    <div className="divide-y divide-slate-100">
                      {mesas.map(m => (
                        <div key={m.id} className="p-3 flex justify-between items-center hover:bg-white px-5 transition-colors">
                          <div className="flex flex-col">
                             <h4 className="font-bold text-sm">Mesa {m.numero}</h4>
                             <span className="text-[9px] font-bold text-slate-400 uppercase">Habilitados: {m.total_habilitados || 'N/A'}</span>
                          </div>
                          <div>
                             {m.resultados_mesa?.length > 0 || m.resultados_mesa?.id ? (
                               <span className="badge badge-green text-[9px] font-black uppercase">Reportada</span>
                             ) : (
                               <span className="badge badge-gray text-[9px] font-black uppercase opacity-30 italic">Pendiente</span>
                             )}
                          </div>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}
            </div>

            {preview && (
              <div className="p-6 space-y-5">
                <div>
                  <div className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-1">Recinto Seleccionado</div>
                  <div className="text-xl font-black text-slate-900 leading-none">{preview.nombre}</div>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div className="bg-slate-50 p-3 rounded-xl border border-slate-100">
                    <div className="text-[9px] font-black text-slate-400 uppercase mb-1">Latitud</div>
                    <div className="font-mono text-xs font-bold text-slate-800">{preview.lat?.toFixed(6) || '--'}</div>
                  </div>
                  <div className="bg-slate-50 p-3 rounded-xl border border-slate-100">
                    <div className="text-[9px] font-black text-slate-400 uppercase mb-1">Longitud</div>
                    <div className="font-mono text-xs font-bold text-slate-800">{preview.lon?.toFixed(6) || '--'}</div>
                  </div>
                </div>

                <div className="space-y-3 bg-red-50/50 p-4 rounded-xl border border-red-100">
                  <div className="flex justify-between items-center text-xs">
                    <span className="font-bold text-slate-500 uppercase tracking-tight">Municipio</span>
                    <span className="font-black text-red-800">{preview.municipio}</span>
                  </div>
                  <div className="flex justify-between items-center text-xs">
                    <span className="font-bold text-slate-500 uppercase tracking-tight">Dirección</span>
                    <span className="font-bold text-slate-800 line-clamp-1">{preview.direccion || '--'}</span>
                  </div>
                </div>

                {!preview.lat && (
                  <button 
                    className="w-full btn btn-gold py-4 rounded-2xl flex items-center justify-center gap-3 text-sm font-black uppercase tracking-widest shadow-xl shadow-yellow-200"
                    onClick={() => openEdit(preview)}
                  >
                    <Navigation size={18} /> LOCALIZAR AHORA
                  </button>
                )}
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Modal Edición GPS - RE-STYLING responsivo */}
      {editMode && selected && (
        <div className="modal-overlay p-4 md:p-6" onClick={e => e.target === e.currentTarget && setEditMode(false)}>
          <div className="modal max-w-lg rounded-[2rem] p-6 sm:p-8">
            <div className="modal-header items-start mb-6">
              <div>
                <h2 className="text-xl font-black uppercase tracking-tight leading-none mb-1">Detalle del Recinto</h2>
                <p className="text-[10px] sm:text-xs font-bold text-slate-400 uppercase tracking-widest">{selected.nombre}</p>
              </div>
              <button 
                onClick={() => setEditMode(false)} 
                className="bg-slate-100 p-2 rounded-full hover:bg-slate-200 transition-colors"
              >
                <X size={20} />
              </button>
            </div>

            <form onSubmit={handleSave} className="space-y-6">
              <div className="space-y-4">
                {selected.municipio === 'Oruro' && (
                  <div className="form-group p-0">
                    <label className="text-[10px] font-black uppercase text-blue-600 mb-1 block">Distrito Municipal (Opcional)</label>
                    <select 
                      className="input py-3 font-bold bg-blue-50/30 border-blue-100 text-blue-800"
                      value={form.distrito}
                      onChange={e => setForm({...form, distrito: e.target.value})}
                    >
                      <option value="">-- Sin Distrito --</option>
                      <option value="DISTRITO 1">DISTRITO 1</option>
                      <option value="DISTRITO 2">DISTRITO 2</option>
                      <option value="DISTRITO 3">DISTRITO 3</option>
                      <option value="DISTRITO 4">DISTRITO 4</option>
                      <option value="DISTRITO 5">DISTRITO 5</option>
                    </select>
                  </div>
                )}

                <div className="form-group p-0">
                  <label className="text-[10px] font-black uppercase text-slate-500 mb-3 block">Haz clic en el mapa para marcar</label>
                  <div className="h-[250px] rounded-2xl overflow-hidden border-4 border-slate-100 shadow-inner">
                    <LocationPicker 
                      lat={form.lat ? parseFloat(form.lat) : null}
                      lon={form.lon ? parseFloat(form.lon) : null}
                      onChange={(lat, lon) => setForm({ ...form, lat: lat.toFixed(6), lon: lon.toFixed(6) })}
                    />
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-4">
                  <div className="form-group p-0">
                    <label className="text-[10px] font-black uppercase text-slate-500 mb-1 block">Latitud</label>
                    <input
                      type="text"
                      className="input py-3 font-bold text-center"
                      value={form.lat}
                      onChange={e => setForm({...form, lat: e.target.value})}
                      placeholder="-17.9647"
                    />
                  </div>
                  <div className="form-group p-0">
                    <label className="text-[10px] font-black uppercase text-slate-500 mb-1 block">Longitud</label>
                    <input
                      type="text"
                      className="input py-3 font-bold text-center"
                      value={form.lon}
                      onChange={e => setForm({...form, lon: e.target.value})}
                      placeholder="-67.1102"
                    />
                  </div>
                </div>
              </div>

              <div className="flex gap-3 pt-2">
                <button 
                   type="button" 
                   className="flex-1 btn btn-outline py-4 rounded-xl font-bold uppercase tracking-widest text-xs" 
                   onClick={() => setEditMode(false)}
                >
                   Cancelar
                </button>
                <button 
                   type="submit" 
                   className="flex-[2] btn btn-gold py-4 rounded-xl font-black uppercase tracking-widest text-xs flex items-center justify-center gap-2" 
                   disabled={saving}
                >
                  {saving ? <Loader2 size={16} className="animate-spin" /> : <Save size={16} />}
                  {saving ? 'Guardando...' : 'Guardar Cambios'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
