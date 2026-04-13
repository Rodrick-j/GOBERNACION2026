'use client'
import { useEffect, useState, useCallback } from 'react'
import { supabase, safeMutation } from '@/lib/supabase'
import { 
  Search, MapPin, ChevronRight, Users, 
  Vote, CheckCircle, TrendingUp, Filter,
  RotateCcw, Activity, Save, Edit2, Plus, 
  Trash2, Shield, Loader2, Landmark, PlusCircle,
  XCircle, AlertCircle, Check, Download, 
  Map, Building2, ShieldCheck
} from 'lucide-react'
import * as XLSX from 'xlsx'

type Mesa = {
  id: number
  numero: string
  recinto_id: number
  delegado?: any
}

type RecintoDetailed = {
  id: number
  nombre: string
  zona_id: number
  localidad: string
  municipio_id: number
  jefe?: any
  mesas: Mesa[]
}

export default function FiltrosTerritorialesPage() {
  const [provincias, setProvincias] = useState<any[]>([])
  const [municipios, setMunicipios] = useState<any[]>([])
  const [selectedProvincia, setSelectedProvincia] = useState<string>('')
  const [selectedMuni, setSelectedMuni] = useState<string>('')
  
  const [recintos, setRecintos] = useState<RecintoDetailed[]>([])
  const [loading, setLoading] = useState(false)
  const [mounted, setMounted] = useState(false)
  const [savingId, setSavingId] = useState<string | number | null>(null)
  
  // -- DISPONIBILIDAD DEPARTAMENTAL --
  const [showAvailable, setShowAvailable] = useState(false)
  const [availableMilitantes, setAvailableMilitantes] = useState<any[]>([])
  const [loadingAvailable, setLoadingAvailable] = useState(false)
  const [searchAvailable, setSearchAvailable] = useState('')

  // -- BUSCADOR INTELIGENTE --
  const [allMunicipios, setAllMunicipios] = useState<any[]>([])
  const [searchQuery, setSearchQuery] = useState('')
  const [showSuggestions, setShowSuggestions] = useState(false)
  const [filteredMuns, setFilteredMuns] = useState<any[]>([])

  // 0. Cargar Todos los Municipios para el Buscador
  useEffect(() => {
    const loadAll = async () => {
      const { data } = await supabase
        .from('municipios')
        .select('id, nombre, provincia_id, provincias(nombre)')
        .neq('nombre', 'Oruro')
        .order('nombre')
      if (data) setAllMunicipios(data)
    }
    loadAll()
  }, [])

  // Filtrar sugerencias
  useEffect(() => {
    if (searchQuery.length < 1) {
      setFilteredMuns([])
      return
    }
    const filtered = allMunicipios.filter(m => 
      m.nombre.toLowerCase().includes(searchQuery.toLowerCase()) || 
      m.provincias?.nombre?.toLowerCase().includes(searchQuery.toLowerCase())
    )
    setFilteredMuns(filtered.slice(0, 8))
  }, [searchQuery, allMunicipios])

  const handleSelectSuggestion = (m: any) => {
    setSelectedProvincia(m.provincia_id.toString())
    setSelectedMuni(m.id.toString())
    setSearchQuery(m.nombre)
    setShowSuggestions(false)
  }

  // Cargar Militantes Disponibles (De todo el Departamento)
  const loadAvailableData = async () => {
    setLoadingAvailable(true)
    const { data, error } = await supabase
      .from('militantes')
      .select(`
        id, nombre, apellido_paterno, ci, telefono, cargo_interno, mesa_id, es_admin,
        municipios(nombre)
      `)
      .is('mesa_id', null)
      .not('cargo_interno', 'eq', 'JEFE DE RECINTO')
      .eq('es_admin', false)
      .order('nombre')

    if (!error && data) {
      setAvailableMilitantes(data)
    }
    setLoadingAvailable(false)
  }

  useEffect(() => {
    if (showAvailable) loadAvailableData()
  }, [showAvailable])

  // 1. Cargar Provincias
  useEffect(() => {
    setMounted(true)
    const loadProvincias = async () => {
      const { data } = await supabase.from('provincias').select('id, nombre').order('nombre')
      if (data) setProvincias(data)
    }
    loadProvincias()
  }, [])

  // 2. Cargar Municipios cuando cambia Provincia
  useEffect(() => {
    if (!selectedProvincia) {
      setMunicipios([])
      setSelectedMuni('')
      return
    }
    const loadMunicipios = async () => {
      const { data } = await supabase
        .from('municipios')
        .select('id, nombre')
        .eq('provincia_id', selectedProvincia)
        .neq('nombre', 'Oruro') 
        .order('nombre')
      if (data) setMunicipios(data)
    }
    loadMunicipios()
  }, [selectedProvincia])

  // 3. Cargar Recintos (Fix Inner Join)
  const loadRecintosData = useCallback(async (isSilent = false) => {
    if (!selectedMuni) {
      setRecintos([])
      return
    }
    if (!isSilent) setLoading(true)
    const { data: rows, error } = await supabase
      .from('recintos')
      .select(`
        id, nombre, zona_id,
        zonas!inner ( id, nombre, municipio_id, municipios(nombre) ),
        militantes ( id, nombre, apellido_paterno, ci, telefono, cargo_interno, mesa_id ),
        mesas (
          id, numero
        )
      `)
      .eq('zonas.municipio_id', selectedMuni)
      .order('nombre')

    if (error) {
      setLoading(false)
      return
    }

    const processed: RecintoDetailed[] = (rows || []).map((r: any) => {
      const allMilitantes = r.militantes || []
      const jefe = allMilitantes.find((m: any) => m.cargo_interno === 'JEFE DE RECINTO')
      
      return {
        id: r.id,
        nombre: r.nombre,
        zona_id: r.zona_id,
        localidad: r.zonas?.nombre || '',
        municipio_id: parseInt(selectedMuni),
        jefe: jefe || null,
        mesas: (r.mesas || []).map((m: any) => ({
          id: m.id,
          numero: m.numero,
          recinto_id: r.id,
          delegado: allMilitantes.find((mil: any) => mil.mesa_id === m.id && mil.cargo_interno !== 'JEFE DE RECINTO') || null
        })).sort((a: any, b: any) => parseInt(a.numero) - parseInt(b.numero))
      }
    })
    setRecintos(processed)
    setLoading(false)
  }, [selectedMuni])

  useEffect(() => {
    loadRecintosData()
  }, [loadRecintosData])

  // --- ACTIONS ---

  const handleAddRecinto = async () => {
    const nombre = prompt("Nombre del recinto:")
    if (!nombre) return
    const localidad = prompt("Localidad:") || "Central"
    setLoading(true)
    let { data: zona } = await supabase.from('zonas').select('id').eq('municipio_id', selectedMuni).ilike('nombre', localidad).single()
    if (!zona) {
      const { data: newZona } = await supabase.from('zonas').insert([{ nombre: localidad, municipio_id: selectedMuni }]).select().single()
      zona = newZona
    }
    if (zona) {
      await supabase.from('recintos').insert([{ nombre, zona_id: zona.id }])
      loadRecintosData(true)
    }
    setLoading(false)
  }

  const handleDeleteRecinto = async (id: number, nombre: string) => {
    if (!confirm(`¿Eliminar recinto "${nombre}"?`)) return
    await supabase.from('recintos').delete().eq('id', id)
    loadRecintosData(true)
  }

  const handleAddMesa = async (recintoId: number, lastMesa: string) => {
    const nextNum = (parseInt(lastMesa) || 0) + 1
    await supabase.from('mesas').insert([{ numero: nextNum.toString(), recinto_id: recintoId }])
    loadRecintosData(true)
  }

  const handleRemoveLastMesa = async (recintoId: number) => {
    const recinto = recintos.find(r => r.id === recintoId)
    if (!recinto || recinto.mesas.length === 0) return
    const lastMesa = recinto.mesas[recinto.mesas.length - 1]
    if (!confirm(`¿Eliminar la última mesa (N° ${lastMesa.numero}) del recinto "${recinto.nombre}"?`)) return
    await supabase.from('mesas').delete().eq('id', lastMesa.id)
    loadRecintosData(true)
  }

  const handleDeleteMesa = async (mesaId: number, numero: string) => {
    if (!confirm(`¿Eliminar mesa ${numero}?`)) return
    await supabase.from('mesas').delete().eq('id', mesaId)
    loadRecintosData(true)
  }

  const handleSaveMilitante = async (recintoId: number, mesaId: number | null, cargo: string, formData: any) => {
    const key = mesaId ? `mesa-${mesaId}` : `jefe-${recintoId}`
    setSavingId(key)
    const payload = {
      nombre: formData.nombre,
      apellido_paterno: formData.apellido,
      ci: formData.ci,
      telefono: formData.telefono,
      recinto_id: recintoId,
      mesa_id: mesaId,
      cargo_interno: cargo,
      municipio_id: parseInt(selectedMuni),
      estado: 'activo'
    }
    const { error } = await safeMutation(() => supabase.from('militantes').upsert(payload, { onConflict: 'ci' }))
    if (error) alert(error.message)
    else loadRecintosData(true)
    setSavingId(null)
  }

  const handleDownloadExcel = () => {
    if (!selectedMuni || recintos.length === 0) return

    const muniName = municipios.find(m => m.id.toString() === selectedMuni)?.nombre || 'Municipio'
    const exportData: any[] = []

    recintos.forEach(rec => {
      // Hilera de Jefe de Recinto
      exportData.push({
        'MUNICIPIO': muniName,
        'LOCALIDAD': rec.localidad,
        'RECINTO': rec.nombre,
        'N° MESA': 'JEFE',
        'CARGO': 'JEFE DE RECINTO',
        'C.I. CARNET': rec.jefe?.ci || '',
        'NOMBRES': rec.jefe?.nombre || '',
        'APELLIDOS': rec.jefe?.apellido_paterno || '',
        'CELULAR': rec.jefe?.telefono || ''
      })

      // Hileras de Mesas
      rec.mesas.forEach(mesa => {
        exportData.push({
          'MUNICIPIO': muniName,
          'LOCALIDAD': rec.localidad,
          'RECINTO': rec.nombre,
          'N° MESA': mesa.numero,
          'CARGO': 'DELEGADO',
          'C.I. CARNET': mesa.delegado?.ci || '',
          'NOMBRES': mesa.delegado?.nombre || '',
          'APELLIDOS': mesa.delegado?.apellido_paterno || '',
          'CELULAR': mesa.delegado?.telefono || ''
        })
      })

      // Espacio opcional entre recintos
      exportData.push({})
    })

    const ws = XLSX.utils.json_to_sheet(exportData)
    const wb = XLSX.utils.book_new()
    XLSX.utils.book_append_sheet(wb, ws, 'Planilla Rural')

    // Ajustar anchos de columna
    const wscols = [
      { wch: 20 }, { wch: 20 }, { wch: 35 }, { wch: 10 }, { wch: 20 }, { wch: 15 }, { wch: 20 }, { wch: 20 }, { wch: 15 }
    ]
    ws['!cols'] = wscols

    XLSX.writeFile(wb, `Planilla_Rural_${muniName}_2026.xlsx`)
  }

  if (!mounted) return null

  return (
    <div className="flex flex-col w-full pb-20 max-w-7xl mx-auto px-4">
      
      {/* 1. Header Premium with Mesh Gradient Look */}
      <div className="relative overflow-hidden rounded-[2.5rem] bg-[#0f172a] p-8 text-white shadow-2xl mb-8 border border-white/10">
        {/* Decorative elements */}
        <div className="absolute -right-20 -top-20 h-64 w-64 rounded-full bg-red-600/20 blur-[100px]" />
        <div className="absolute -left-20 -bottom-20 h-64 w-64 rounded-full bg-blue-600/20 blur-[100px]" />
        
        <div className="relative z-10 flex flex-col md:flex-row justify-between items-start md:items-center gap-6">
          <div className="flex items-center gap-5">
            <div className="flex h-16 w-16 items-center justify-center rounded-2xl bg-gradient-to-br from-red-600 to-red-800 shadow-lg shadow-red-900/20 ring-1 ring-white/20">
              <Landmark size={32} className="text-white" />
            </div>
            <div>
              <div className="flex items-center gap-2">
                <h1 className="text-3xl font-black uppercase italic tracking-tighter leading-none">
                  Gestión <span className="text-red-500">Territorial</span>
                </h1>
                <div className="px-2 py-0.5 rounded-full bg-red-500/10 border border-red-500/20 text-[10px] font-bold text-red-500 uppercase tracking-widest">Rural 2026</div>
              </div>
              <p className="mt-2 text-slate-400 font-medium text-sm max-w-md italic">
                Control estructural y auditoría de la cadena de mando en zonas rurales. 
                Monitoreo en tiempo real de la estructura partidaria.
              </p>
            </div>
          </div>
          <div className="flex flex-wrap gap-3">
             <div className="flex flex-col items-end px-4 border-r border-white/10">
                <span className="text-[10px] font-bold text-slate-500 uppercase tracking-widest">Estado Padron</span>
                <span className="text-lg font-black text-green-400">ACTIVO</span>
             </div>
             <button 
               onClick={() => { setSelectedProvincia(''); setSelectedMuni(''); setSearchQuery('') }} 
               className="group flex items-center gap-2 bg-white/5 hover:bg-white/10 px-5 py-3 rounded-2xl font-bold text-[11px] uppercase tracking-widest border border-white/10 transition-all hover:scale-105 active:scale-95"
             >
               <RotateCcw size={14} className="group-hover:rotate-180 transition-transform duration-500" />
               Reiniciar Vista
             </button>
             <button 
               onClick={() => setShowAvailable(true)} 
               className="group flex items-center gap-2 bg-red-600 hover:bg-red-700 text-white px-5 py-3 rounded-2xl font-bold text-[11px] uppercase tracking-widest shadow-xl shadow-red-900/20 transition-all hover:scale-105 active:scale-95"
             >
               <Users size={14} className="group-hover:animate-pulse" />
               Personal Disponible (Dpto)
             </button>
          </div>
        </div>
      </div>

      {/* 2. Unified Control Toolbar */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-4 mb-8">
          <div className="lg:col-span-5 relative group">
              <input 
                type="text" 
                value={searchQuery}
                onChange={e => { setSearchQuery(e.target.value); setShowSuggestions(true) }}
                onFocus={() => setShowSuggestions(true)}
                placeholder="Busca municipio o provincia..."
                className="w-full bg-white border border-slate-200 rounded-[1.5rem] px-8 py-4 text-sm font-bold uppercase outline-none focus:ring-4 focus:ring-red-600/5 focus:border-red-600 shadow-sm transition-all placeholder:text-slate-300 placeholder:normal-case placeholder:font-medium"
              />
              <div className="absolute inset-y-0 right-3 flex items-center">
                <div className="px-3 py-1.5 rounded-xl bg-slate-50 border border-slate-200 text-[10px] font-black text-slate-400 uppercase tracking-tight">Inteligente</div>
              </div>

              {/* Sugerencias Autocompletado */}
              {showSuggestions && filteredMuns.length > 0 && (
                <div className="absolute z-50 left-0 right-0 mt-3 bg-white border border-slate-100 rounded-[2rem] shadow-2xl overflow-hidden animate-in fade-in zoom-in-95 duration-200 ring-1 ring-black/5">
                  <div className="px-5 py-3 bg-slate-50 border-b border-slate-100 flex justify-between items-center">
                    <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest">Sugerencias encontradas</span>
                    <span className="text-[10px] font-bold text-red-600">{filteredMuns.length} resultados</span>
                  </div>
                  {filteredMuns.map(m => (
                    <button 
                      key={m.id}
                      onClick={() => handleSelectSuggestion(m)}
                      className="w-full px-6 py-4 text-left hover:bg-red-50/50 flex items-center justify-between group transition-all border-b border-slate-50 last:border-0"
                    >
                      <div className="flex items-center gap-4">
                        <div className="w-10 h-10 rounded-xl bg-slate-100 flex items-center justify-center text-slate-400 group-hover:bg-red-600 group-hover:text-white transition-all shadow-sm">
                          <MapPin size={16} />
                        </div>
                        <div>
                          <p className="text-sm font-black text-slate-900 uppercase group-hover:text-red-700">{m.nombre}</p>
                          <p className="text-[10px] font-bold text-slate-400 uppercase">Provincia {m.provincias?.nombre}</p>
                        </div>
                      </div>
                      <ChevronRight size={16} className="text-slate-200 group-hover:text-red-600 group-hover:translate-x-1 transition-all" />
                    </button>
                  ))}
                </div>
              )}
          </div>

          <div className="lg:col-span-3">
              <div className="relative h-full">
                <select 
                  value={selectedProvincia} 
                  onChange={e => setSelectedProvincia(e.target.value)} 
                  className="w-full h-full bg-white border border-slate-200 rounded-[1.5rem] px-6 py-4 text-sm font-bold uppercase outline-none focus:ring-4 focus:ring-red-600/5 focus:border-red-600 shadow-sm appearance-none cursor-pointer"
                >
                  <option value="">Elegir Provincia</option>
                  {provincias.map(p => <option key={p.id} value={p.id}>{p.nombre}</option>)}
                </select>
                <Filter size={16} className="absolute right-5 top-1/2 -translate-y-1/2 text-slate-400 pointer-events-none" />
              </div>
          </div>

          <div className="lg:col-span-4 flex gap-3">
              <div className="flex-1 relative">
                <select 
                  value={selectedMuni} 
                  onChange={e => { setSelectedMuni(e.target.value); setSearchQuery('') }} 
                  disabled={!selectedProvincia} 
                  className="w-full h-full bg-white border border-slate-200 rounded-[1.5rem] px-6 py-4 text-sm font-bold uppercase outline-none focus:ring-4 focus:ring-red-600/5 focus:border-red-600 shadow-sm appearance-none cursor-pointer disabled:bg-slate-50 disabled:text-slate-300 disabled:cursor-not-allowed"
                >
                  <option value="">Municipio Rural</option>
                  {municipios.map(m => <option key={m.id} value={m.id}>{m.nombre}</option>)}
                </select>
                < Landmark size={16} className="absolute right-5 top-1/2 -translate-y-1/2 text-slate-400 pointer-events-none" />
              </div>

              {selectedMuni && (
                <div className="flex gap-2 animate-in fade-in slide-in-from-right-4 duration-300">
                  <button 
                    onClick={handleDownloadExcel} 
                    className="flex h-full items-center justify-center bg-green-600 text-white w-14 rounded-2xl hover:bg-green-700 shadow-lg shadow-green-900/20 transition-all hover:scale-105"
                    title="Descargar Excel"
                  >
                    <Download size={20} />
                  </button>
                  <button 
                    onClick={handleAddRecinto} 
                    className="flex h-full items-center justify-center bg-slate-900 text-white w-14 rounded-2xl hover:bg-black shadow-lg shadow-slate-900/20 transition-all hover:scale-105"
                    title="Nuevo Recinto"
                  >
                    <PlusCircle size={20} />
                  </button>
                </div>
              )}
          </div>
      </div>

      {/* 2.5 Territorial Quick Stats (Fills the space meaningfully) */}
      {!selectedMuni ? (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-12 animate-in fade-in slide-in-from-bottom-4 duration-500">
           {[
             { label: 'Provincias', val: provincias.length, icon: Map, color: 'text-blue-600', bg: 'bg-blue-50' },
             { label: 'Municipios Rurales', val: allMunicipios.length, icon: Landmark, color: 'text-red-600', bg: 'bg-red-50' },
             { label: 'Recintos Registrados', val: '~ 320', icon: Building2, color: 'text-amber-600', bg: 'bg-amber-50' },
             { label: 'Estructura Electoral', val: 'ORURO-2026', icon: ShieldCheck, color: 'text-emerald-600', bg: 'bg-emerald-50' }
           ].map((stat, i) => (
             <div key={i} className="bg-white p-6 rounded-[2rem] border border-slate-100 shadow-sm hover:shadow-md transition-shadow flex items-center gap-5">
                <div className={`w-14 h-14 rounded-2xl ${stat.bg} ${stat.color} flex items-center justify-center`}>
                  <stat.icon size={24} />
                </div>
                <div>
                   <p className="text-[10px] font-black text-slate-400 uppercase tracking-widest">{stat.label}</p>
                   <p className="text-xl font-black text-slate-900">{stat.val}</p>
                </div>
             </div>
           ))}
        </div>
      ) : (
        <div className="flex items-center gap-4 mb-8 px-2 animate-in fade-in duration-300">
           <div className="h-0.5 flex-1 bg-slate-100"></div>
           <div className="px-6 py-2 rounded-full bg-slate-900 text-white text-[10px] font-black uppercase tracking-[0.2em]">
             Resultados para {municipios.find(m => m.id.toString() === selectedMuni)?.nombre}
           </div>
           <div className="h-0.5 flex-1 bg-slate-100"></div>
        </div>
      )}

      {showSuggestions && <div className="fixed inset-0 z-40 bg-transparent" onClick={() => setShowSuggestions(false)}></div>}

      {/* 3. Recintos Empty State */}
      {loading ? (
        <div className="py-24 flex flex-col items-center justify-center text-slate-400 gap-4">
          <div className="relative">
            <Loader2 size={48} className="animate-spin text-red-600" />
            <div className="absolute inset-0 flex items-center justify-center">
              <div className="w-2 h-2 bg-red-600 rounded-full" />
            </div>
          </div>
          <p className="text-xs font-black uppercase tracking-[0.3em] text-slate-500 animate-pulse">Procesando Territorio...</p>
        </div>
      ) : !selectedMuni ? (
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8 animate-in fade-in slide-in-from-bottom-6 duration-700">
           {/* Left: Enhanced Waiting Message */}
           <div className="flex flex-col items-center justify-center p-16 rounded-[3rem] bg-white border-2 border-dashed border-slate-100 text-center space-y-8 shadow-sm">
              <div className="relative">
                 <div className="absolute inset-0 bg-red-600/5 blur-[40px] rounded-full scale-150" />
                 <Landmark size={100} className="relative z-10 text-slate-300" />
              </div>
              <div className="space-y-3">
                 <p className="text-2xl font-black text-slate-900 uppercase italic leading-none">Esperando Selección</p>
                 <p className="text-xs font-medium text-slate-400 tracking-wider max-w-sm mx-auto">
                   Selecciona una provincia y municipio en la barra superior para auditar la estructura rural.
                 </p>
              </div>
              <div className="flex gap-3">
                 <div className="w-2 h-2 rounded-full bg-slate-200" />
                 <div className="w-2 h-2 rounded-full bg-red-600 animate-pulse" />
                 <div className="w-2 h-2 rounded-full bg-slate-200" />
              </div>
           </div>

           {/* Right: Structural Summary */}
           <div className="bg-[#0f172a] rounded-[3rem] p-12 text-white shadow-2xl relative overflow-hidden flex flex-col justify-center">
              <div className="absolute -bottom-20 -right-20 opacity-10 rotate-12"><Shield size={250} /></div>
              <div className="relative z-10 space-y-10">
                 <div>
                    <div className="flex items-center gap-3 mb-6">
                      <div className="w-2 h-8 bg-red-600 rounded-full" />
                      <h3 className="text-xs font-black text-white uppercase tracking-[0.3em]">Resumen del Sistema</h3>
                    </div>
                    <div className="grid grid-cols-1 gap-4">
                       <div className="flex justify-between items-center bg-white/5 p-6 rounded-[2rem] border border-white/10 backdrop-blur-sm">
                          <div className="flex items-center gap-4">
                            <div className="p-3 bg-blue-500/10 rounded-2xl text-blue-400"><Map size={20} /></div>
                            <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest">Provincias Registradas</span>
                          </div>
                          <span className="text-3xl font-black text-white">{provincias.length}</span>
                       </div>
                       <div className="flex justify-between items-center bg-white/5 p-6 rounded-[2rem] border border-white/10 backdrop-blur-sm">
                          <div className="flex items-center gap-4">
                            <div className="p-3 bg-red-500/10 rounded-2xl text-red-400"><Landmark size={20} /></div>
                            <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest">Municipios Rurales</span>
                          </div>
                          <span className="text-3xl font-black text-white">{allMunicipios.length}</span>
                       </div>
                    </div>
                 </div>
                 <div className="pt-8 border-t border-white/10">
                    <p className="text-[11px] font-medium text-slate-400 italic leading-relaxed">
                      "La organización del territorio es el pilar fundamental para la transparencia electoral en 2026."
                    </p>
                 </div>
              </div>
           </div>
        </div>
      ) : (
        <div className="space-y-10">
          {recintos.map((recinto) => (
            <div key={recinto.id} className="space-y-4">
              <RecintoHeaderComp 
                recinto={recinto} 
                onRefresh={loadRecintosData} 
                onAddMesa={() => handleAddMesa(recinto.id, recinto.mesas[recinto.mesas.length-1]?.numero || '0')}
                onRemoveMesa={() => handleRemoveLastMesa(recinto.id)}
                onDelete={() => handleDeleteRecinto(recinto.id, recinto.nombre)}
              />
              <div className="bg-white border border-slate-100 shadow-xl rounded-3xl overflow-hidden">
                <div className="overflow-x-auto">
                  <table className="w-full text-left border-collapse min-w-[800px]">
                    <thead>
                      <tr className="bg-slate-50 border-b border-slate-100">
                        <th className="py-4 px-6 text-[9px] font-black text-slate-400 uppercase w-20">N° Mesa</th>
                        <th className="py-4 px-4 text-[9px] font-black text-slate-400 uppercase w-40">Cargo</th>
                        <th className="py-4 px-2 text-[9px] font-black text-slate-400 uppercase">C.I. Carnet</th>
                        <th className="py-4 px-2 text-[9px] font-black text-slate-400 uppercase">Nombres</th>
                        <th className="py-4 px-2 text-[9px] font-black text-slate-400 uppercase">Apellidos</th>
                        <th className="py-4 px-2 text-[9px] font-black text-slate-400 uppercase">Celular</th>
                        <th className="py-4 px-6 text-right text-[9px] font-black text-slate-400 uppercase w-24">Acción</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-100 bg-white">
                      <RecordRow 
                        item={{ numero: 'J', cargo: 'JEFE DE RECINTO', data: recinto.jefe }} 
                        onSave={(data) => handleSaveMilitante(recinto.id, null, 'JEFE DE RECINTO', data)}
                        isSaving={savingId === `jefe-${recinto.id}`}
                      />
                      {recinto.mesas.map((mesa) => (
                        <RecordRow 
                          key={mesa.id}
                          item={{ id: mesa.id, numero: mesa.numero, cargo: 'DELEGADO', data: mesa.delegado }} 
                          onSave={(data) => handleSaveMilitante(recinto.id, mesa.id, 'DELEGADO', data)}
                          onDelete={() => handleDeleteMesa(mesa.id, mesa.numero)}
                          isSaving={savingId === `mesa-${mesa.id}`}
                        />
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

    {/* MODAL: PERSONAL DISPONIBLE (DEPARTAMENTAL) */}
    {showAvailable && (
      <div className="fixed inset-0 z-[100] flex items-center justify-center p-4 sm:p-6">
        <div className="absolute inset-0 bg-slate-950/40 backdrop-blur-md transition-opacity" onClick={() => setShowAvailable(false)}></div>
        
        <div className="relative bg-white w-full max-w-4xl max-h-[85vh] rounded-[2.5rem] shadow-2xl flex flex-col overflow-hidden animate-in fade-in zoom-in-95 duration-200 border border-slate-100">
          {/* Header del Modal */}
          <div className="p-8 bg-slate-50 border-b border-slate-100 flex flex-col md:flex-row justify-between items-start md:items-center gap-4">
            <div className="flex items-center gap-4">
              <div className="w-14 h-14 bg-red-600 text-white rounded-2xl flex items-center justify-center shadow-lg shadow-red-600/20">
                <Users size={28} />
              </div>
              <div>
                <h2 className="text-2xl font-black text-slate-900 uppercase tracking-tighter italic">Personal Sin Asignación</h2>
                <p className="text-[10px] font-black text-red-500 uppercase tracking-[0.2em]">Disponibilidad Departamental Oruro 2026</p>
              </div>
            </div>
            
            <div className="flex items-center gap-3 w-full md:w-auto">
              <div className="relative flex-1">
                <input 
                  type="text"
                  placeholder="Buscar disponible..."
                  value={searchAvailable}
                  onChange={e => setSearchAvailable(e.target.value)}
                  className="w-full bg-white border border-slate-200 rounded-xl px-5 py-3 text-xs font-bold uppercase outline-none focus:ring-4 focus:ring-red-600/5 focus:border-red-600 transition-all pr-10"
                />
                <Search size={14} className="absolute right-4 top-1/2 -translate-y-1/2 text-slate-300" />
              </div>
              <button 
                onClick={() => setShowAvailable(false)}
                className="p-3 bg-slate-200 text-slate-500 rounded-xl hover:bg-slate-300 transition-all"
              >
                <XCircle size={20} />
              </button>
            </div>
          </div>

          {/* Cuerpo del Modal (Tabla) */}
          <div className="flex-1 overflow-y-auto p-4 sm:p-8 custom-scrollbar bg-white">
            {loadingAvailable ? (
              <div className="h-64 flex flex-col items-center justify-center gap-4">
                <Loader2 size={40} className="text-red-600 animate-spin" />
                <p className="text-[10px] font-black text-slate-400 uppercase tracking-widest">Consultando Base de Datos...</p>
              </div>
            ) : availableMilitantes.length === 0 ? (
              <div className="h-64 flex flex-col items-center justify-center gap-4 text-center">
                <div className="w-16 h-16 bg-slate-100 rounded-full flex items-center justify-center text-slate-300">
                  <Activity size={32} />
                </div>
                <div>
                   <p className="text-sm font-black text-slate-900 uppercase">Sin personal disponible</p>
                   <p className="text-[10px] font-bold text-slate-400 uppercase tracking-widest">Todo el padrón ya cuenta con responsabilidades asignadas.</p>
                </div>
              </div>
            ) : (
              <div className="overflow-x-auto rounded-2xl border border-slate-100">
                <table className="w-full text-left border-collapse">
                  <thead className="sticky top-0 bg-slate-900 text-white z-10">
                    <tr>
                      <th className="py-4 px-6 text-[9px] font-black uppercase tracking-widest">Carnet / C.I.</th>
                      <th className="py-4 px-4 text-[9px] font-black uppercase tracking-widest">Militante Disponible</th>
                      <th className="py-4 px-4 text-[9px] font-black uppercase tracking-widest">Ubicación</th>
                      <th className="py-4 px-4 text-[9px] font-black uppercase tracking-widest">Celular</th>
                      <th className="py-4 px-6 text-right text-[9px] font-black uppercase tracking-widest">Estado</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-100">
                    {availableMilitantes
                      .filter(m => 
                        m.nombre?.toLowerCase().includes(searchAvailable.toLowerCase()) || 
                        m.apellido_paterno?.toLowerCase().includes(searchAvailable.toLowerCase()) ||
                        m.ci?.toLowerCase().includes(searchAvailable.toLowerCase())
                      )
                      .map((m) => (
                      <tr key={m.id} className="hover:bg-red-50/50 transition-colors group">
                        <td className="py-4 px-6">
                           <span className="text-xs font-black text-slate-900 uppercase">{m.ci}</span>
                        </td>
                        <td className="py-4 px-4">
                           <div className="flex flex-col">
                              <span className="text-xs font-black text-slate-800 uppercase leading-none">{m.nombre} {m.apellido_paterno}</span>
                           </div>
                        </td>
                        <td className="py-4 px-4">
                           <div className="flex items-center gap-2">
                              <div className="w-1.5 h-1.5 rounded-full bg-slate-300"></div>
                              <span className="text-[10px] font-bold text-slate-500 uppercase">{m.municipios?.nombre || 'S/M'}</span>
                           </div>
                        </td>
                        <td className="py-4 px-4">
                           <span className="text-xs font-bold text-slate-400 tabular-nums">{m.telefono || 'Sin número'}</span>
                        </td>
                        <td className="py-4 px-6 text-right">
                           <span className="px-3 py-1 bg-emerald-50 text-emerald-600 text-[10px] font-black rounded-lg uppercase tracking-widest border border-emerald-100">Disponible</span>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>

          {/* Footer del Modal */}
          <div className="p-6 bg-slate-950 text-white flex justify-between items-center">
            <div className="flex items-center gap-4">
               <div className="flex -space-x-2">
                  <div className="w-8 h-8 rounded-full bg-red-600 border-2 border-slate-950 flex items-center justify-center text-[10px] font-black">1</div>
                  <div className="w-8 h-8 rounded-full bg-slate-800 border-2 border-slate-950 flex items-center justify-center text-[10px] font-black">2</div>
               </div>
               <p className="text-[10px] font-bold text-slate-400 uppercase tracking-widest">Lista generada en base a criterios de auditoría electoral.</p>
            </div>
            <div className="flex items-baseline gap-2">
               <span className="text-2xl font-black text-red-500">{availableMilitantes.length}</span>
               <span className="text-[10px] font-black text-slate-400 uppercase">Perfiles Libres</span>
            </div>
          </div>
        </div>
      </div>
    )}
  </div>
)
}
function RecintoHeaderComp({ recinto, onRefresh, onAddMesa, onRemoveMesa, onDelete }: any) {
  const [valNombre, setValNombre] = useState(recinto.nombre)
  const [valLocalidad, setValLocalidad] = useState(recinto.localidad)
  const [loading, setLoading] = useState(false)

  const hasChanges = valNombre !== recinto.nombre || valLocalidad !== recinto.localidad

  const handleSaveHeader = async () => {
    setLoading(true)
    if (valNombre !== recinto.nombre) {
      await supabase.from('recintos').update({ nombre: valNombre }).eq('id', recinto.id)
    }
    if (valLocalidad !== recinto.localidad) {
      await supabase.from('zonas').update({ nombre: valLocalidad }).eq('id', recinto.zona_id)
    }
    await onRefresh(true)
    setLoading(false)
  }

  return (
    <div className="flex flex-col md:flex-row items-center justify-between gap-6 px-4 py-2 bg-slate-50/50 rounded-[2rem] border border-slate-100/50">
      <div className="flex items-center gap-6 flex-1 w-full">
        <div className="relative group/avatar">
          <div className="absolute inset-0 bg-red-600 blur-[15px] opacity-20 group-hover/avatar:opacity-40 transition-opacity rounded-full" />
          <div className="relative w-16 h-16 bg-gradient-to-br from-red-600 to-red-800 text-white rounded-[1.25rem] flex items-center justify-center font-black text-2xl shadow-xl ring-4 ring-white shrink-0 transition-transform group-hover/avatar:scale-105">
            {valNombre[0]}
          </div>
        </div>
        
        <div className="space-y-2 flex-1 min-w-0">
          <div className="flex items-center gap-3">
             <input 
               value={valNombre}
               onChange={e => setValNombre(e.target.value)}
               className="text-2xl font-black text-slate-900 uppercase tracking-tighter bg-transparent border-none p-0 focus:ring-0 outline-none w-full hover:bg-slate-200/30 rounded-lg px-2 -ml-2 transition-all"
               placeholder="Nombre del recinto..."
             />
             <div className="hidden sm:flex items-center gap-1 px-2 py-1 rounded-full bg-slate-900/5 text-[9px] font-black text-slate-400 uppercase tracking-widest">
                <Landmark size={10} /> Recinto
             </div>
          </div>
          <div className="flex items-center gap-2 bg-white px-3 py-1.5 rounded-xl border border-slate-100 w-fit shadow-sm">
             <MapPin size={12} className="text-red-600" />
             <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest border-r border-slate-100 pr-2">Localidad:</span>
             <input 
               value={valLocalidad}
               onChange={e => setValLocalidad(e.target.value)}
               className="text-sm font-black text-slate-800 uppercase bg-transparent border-none p-0 focus:ring-0 outline-none w-48 md:w-72 hover:bg-slate-100 rounded-lg px-2 transition-all"
               placeholder="Ingresar..."
             />
          </div>
        </div>
      </div>

      <div className="flex items-center gap-6 w-full md:w-auto justify-between md:justify-end">
         <div className="flex items-center gap-6">
            <div className="text-right">
               <div className="text-[10px] font-black text-slate-400 uppercase mb-1 tracking-widest">Capacidad Real</div>
               <div className="flex items-baseline gap-1 justify-end">
                  <span className="text-3xl font-black text-slate-900 leading-none">{recinto.mesas.length}</span>
                  <span className="text-xs font-black text-slate-400 uppercase italic">Mesas</span>
               </div>
            </div>
            
            <div className="flex flex-col gap-1">
               <button 
                 onClick={onAddMesa} 
                 className="flex items-center justify-center bg-slate-900 text-white w-10 h-10 rounded-xl hover:bg-black transition-all shadow-md active:scale-95 group"
                 title="Añadir Mesa"
               >
                 <Plus size={18} className="group-hover:rotate-90 transition-transform" />
               </button>
               <button 
                 onClick={onRemoveMesa} 
                 disabled={recinto.mesas.length === 0}
                 className="flex items-center justify-center bg-white border border-slate-200 text-slate-400 w-10 h-10 rounded-xl hover:bg-slate-50 hover:text-red-600 transition-all shadow-sm active:scale-95 disabled:opacity-30 disabled:cursor-not-allowed"
                 title="Quitar Mesa"
               >
                 <div className="w-4 h-0.5 bg-current rounded-full" />
               </button>
            </div>

            {hasChanges && (
              <button 
                onClick={handleSaveHeader}
                className="flex items-center gap-2 bg-emerald-600 text-white px-5 py-3 rounded-2xl font-black text-[10px] uppercase shadow-xl shadow-emerald-600/20 active:scale-95 transition-all animate-in zoom-in-90"
              >
                {loading ? <Loader2 size={12} className="animate-spin" /> : <Save size={14} />}
                Actualizar
              </button>
            )}
         </div>

         <div className="h-12 w-px bg-slate-200 hidden sm:block" />

         <button 
           onClick={onDelete} 
           className="bg-red-600 text-white p-4 rounded-2xl hover:bg-red-700 transition-all shadow-xl shadow-red-600/20 active:scale-90 group"
           title="Eliminar Recinto"
         >
           <Trash2 size={24} className="group-hover:animate-bounce" />
         </button>
      </div>
    </div>
  )
}

function RecordRow({ item, onSave, onDelete, isSaving }: { item: any, onSave: (data: any) => void, onDelete?: () => void, isSaving: boolean }) {
  const [formData, setFormData] = useState({ ci: item.data?.ci || '', nombre: item.data?.nombre || '', apellido: item.data?.apellido_paterno || '', telefono: item.data?.telefono || '' })
  useEffect(() => { setFormData({ ci: item.data?.ci || '', nombre: item.data?.nombre || '', apellido: item.data?.apellido_paterno || '', telefono: item.data?.telefono || '' }) }, [item.data])
  const hasChanges = formData.ci !== (item.data?.ci || '') || formData.nombre !== (item.data?.nombre || '') || formData.apellido !== (item.data?.apellido_paterno || '') || formData.telefono !== (item.data?.telefono || '')
  
  const isJefe = item.cargo === 'JEFE DE RECINTO'

  return (
    <tr className={`${isJefe ? 'bg-red-600/[0.02]' : 'hover:bg-slate-50/50'} transition-all group border-b border-slate-50 last:border-0`}>
      <td className="py-4 px-6">
        <div className={`w-10 h-10 rounded-xl flex items-center justify-center font-black text-[12px] shadow-sm ${isJefe ? 'bg-slate-900 text-white ring-4 ring-slate-100' : 'bg-slate-100 text-slate-600'}`}>
          {item.numero === 'J' ? <Shield size={14} /> : item.numero}
        </div>
      </td>
      <td className="py-4 px-4">
        <span className={`text-[9px] font-black uppercase px-3 py-1.5 rounded-xl border tracking-[0.1em] flex items-center justify-center w-fit shadow-xs ${isJefe ? 'bg-red-600 border-red-700 text-white' : 'bg-white border-slate-200 text-slate-400'}`}>
          {item.cargo}
        </span>
      </td>
      <td className="py-3 px-2">
        <input 
          value={formData.ci} 
          onChange={e => setFormData({ ...formData, ci: e.target.value })} 
          placeholder="Carnet..." 
          className="w-full bg-white border border-slate-300 rounded-xl py-3.5 px-4 text-sm font-black uppercase focus:ring-4 focus:ring-red-600/5 focus:border-red-600 outline-none transition-all shadow-sm text-slate-900 placeholder:text-slate-300" 
        />
      </td>
      <td className="py-3 px-2">
        <input 
          value={formData.nombre} 
          onChange={e => setFormData({ ...formData, nombre: e.target.value })} 
          placeholder="Nombres..." 
          className="w-full bg-white border border-slate-300 rounded-xl py-3.5 px-4 text-sm font-black uppercase focus:ring-4 focus:ring-red-600/5 focus:border-red-600 outline-none transition-all shadow-sm text-slate-900 placeholder:text-slate-300" 
        />
      </td>
      <td className="py-3 px-2">
        <input 
          value={formData.apellido} 
          onChange={e => setFormData({ ...formData, apellido: e.target.value })} 
          placeholder="Apellidos..." 
          className="w-full bg-white border border-slate-300 rounded-xl py-3.5 px-4 text-sm font-black uppercase focus:ring-4 focus:ring-red-600/5 focus:border-red-600 outline-none transition-all shadow-sm text-slate-900 placeholder:text-slate-300" 
        />
      </td>
      <td className="py-3 px-2">
        <input 
          value={formData.telefono} 
          onChange={e => setFormData({ ...formData, telefono: e.target.value })} 
          placeholder="Celular" 
          className="w-full bg-white border border-slate-300 rounded-xl py-3.5 px-4 text-sm font-black focus:ring-4 focus:ring-red-600/5 focus:border-red-600 outline-none transition-all shadow-sm text-slate-900 placeholder:text-slate-300" 
        />
      </td>
      <td className="py-4 px-6 text-right">
        <div className="flex items-center justify-end gap-3">
          <button 
            onClick={() => onSave(formData)} 
            disabled={!hasChanges || isSaving || !formData.ci} 
            className={`w-10 h-10 flex items-center justify-center rounded-xl transition-all shadow-lg ${hasChanges ? 'bg-emerald-600 text-white hover:scale-110 shadow-emerald-600/20' : 'bg-slate-100 text-slate-300 pointer-events-none'}`}
          >
            {isSaving ? <Loader2 size={16} className="animate-spin" /> : <Save size={18} />}
          </button>
          {onDelete && (
            <button 
              onClick={onDelete} 
              className="w-10 h-10 flex items-center justify-center rounded-xl bg-red-50 text-red-500 hover:bg-red-600 hover:text-white transition-all active:scale-90 shadow-sm"
              title="Eliminar Fila"
            >
              <Trash2 size={16} />
            </button>
          )}
        </div>
      </td>
    </tr>
  )
}

