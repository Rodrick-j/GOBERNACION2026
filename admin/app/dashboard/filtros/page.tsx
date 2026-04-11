'use client'
import { useEffect, useState, useCallback } from 'react'
import { supabase, safeMutation } from '@/lib/supabase'
import { 
  Search, MapPin, ChevronRight, Users, 
  Vote, CheckCircle, TrendingUp, Filter,
  RotateCcw, Activity, Save, Edit2, Plus, 
  Trash2, Shield, Loader2, Landmark, PlusCircle,
  XCircle, AlertCircle, Check, Download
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
  const loadRecintosData = useCallback(async () => {
    if (!selectedMuni) {
      setRecintos([])
      return
    }
    setLoading(true)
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
      loadRecintosData()
    }
    setLoading(false)
  }

  const handleDeleteRecinto = async (id: number, nombre: string) => {
    if (!confirm(`¿Eliminar recinto "${nombre}"?`)) return
    await supabase.from('recintos').delete().eq('id', id)
    loadRecintosData()
  }

  const handleAddMesa = async (recintoId: number, lastMesa: string) => {
    const nextNum = (parseInt(lastMesa) || 0) + 1
    await supabase.from('mesas').insert([{ numero: nextNum.toString(), recinto_id: recintoId }])
    loadRecintosData()
  }

  const handleDeleteMesa = async (mesaId: number, numero: string) => {
    if (!confirm(`¿Eliminar mesa ${numero}?`)) return
    await supabase.from('mesas').delete().eq('id', mesaId)
    loadRecintosData()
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
    else loadRecintosData()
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
      
      {/* 1. Header */}
      <div className="relative bg-slate-900 rounded-3xl p-6 text-white shadow-xl border border-white/5 mb-6 overflow-hidden">
        <div className="absolute -bottom-10 -right-10 opacity-5 pointer-events-none"><Landmark size={150} /></div>
        <div className="relative z-10 flex justify-between items-center">
          <div className="flex items-center gap-4">
            <div className="p-2.5 bg-red-600 rounded-xl"><Shield size={20} className="text-white" /></div>
            <div>
              <h1 className="text-xl font-black uppercase italic tracking-tight">Registro Rural <span className="text-red-500">2026</span></h1>
              <p className="text-slate-400 font-bold text-[10px] uppercase tracking-widest mt-1">Gestión Estructural y Territorial</p>
            </div>
          </div>
          <button onClick={() => { setSelectedProvincia(''); setSelectedMuni(''); setSearchQuery('') }} className="bg-white/5 hover:bg-white/10 px-4 py-2 rounded-lg font-bold text-[9px] uppercase border border-white/5">Reiniciar</button>
        </div>
      </div>

      {/* 2. Filtros */}
      <div className="bg-white rounded-2xl p-4 shadow-lg border border-slate-100 flex flex-col md:flex-row gap-4 mb-4">
          <div className="flex-1 space-y-1 relative">
              <label className="text-[9px] font-black text-slate-400 uppercase ml-1">Buscador Inteligente</label>
              <div className="relative">
                <Search size={14} className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400" />
                <input 
                  type="text" 
                  value={searchQuery}
                  onChange={e => { setSearchQuery(e.target.value); setShowSuggestions(true) }}
                  onFocus={() => setShowSuggestions(true)}
                  placeholder="Escribe el municipio..."
                  className="w-full bg-slate-50 border border-slate-200 rounded-xl pl-10 pr-4 py-2 text-xs font-black uppercase outline-none focus:ring-2 focus:ring-red-600/10 focus:border-red-600 transition-all"
                />
              </div>

              {/* Sugerencias Autocompletado */}
              {showSuggestions && filteredMuns.length > 0 && (
                <div className="absolute z-50 left-0 right-0 mt-2 bg-white border border-slate-100 rounded-2xl shadow-2xl overflow-hidden animate-in fade-in slide-in-from-top-2">
                  {filteredMuns.map(m => (
                    <button 
                      key={m.id}
                      onClick={() => handleSelectSuggestion(m)}
                      className="w-full px-5 py-3 text-left hover:bg-slate-50 flex items-center justify-between group transition-colors border-b border-slate-50 last:border-0"
                    >
                      <div>
                        <p className="text-[10px] font-black text-slate-900 uppercase">{m.nombre}</p>
                        <p className="text-[8px] font-bold text-slate-400 uppercase tracking-tighter">Provincia {m.provincias?.nombre}</p>
                      </div>
                      <ChevronRight size={12} className="text-slate-200 group-hover:text-red-600 transition-colors" />
                    </button>
                  ))}
                </div>
              )}
          </div>

          <div className="flex-1 space-y-1">
              <label className="text-[9px] font-black text-slate-400 uppercase ml-1">Provincia</label>
              <select value={selectedProvincia} onChange={e => setSelectedProvincia(e.target.value)} className="w-full bg-slate-50 border border-slate-200 rounded-xl px-4 py-2 text-xs font-black uppercase outline-none">
                <option value="">Provincia...</option>
                {provincias.map(p => <option key={p.id} value={p.id}>{p.nombre}</option>)}
              </select>
          </div>
          <div className="flex-1 space-y-1">
              <label className="text-[9px] font-black text-slate-400 uppercase ml-1">Municipio Rural</label>
              <select value={selectedMuni} onChange={e => { setSelectedMuni(e.target.value); setSearchQuery('') }} disabled={!selectedProvincia} className="w-full bg-slate-50 border border-slate-200 rounded-xl px-4 py-2 text-xs font-black uppercase outline-none disabled:opacity-30">
                <option value="">Municipio...</option>
                {municipios.map(m => <option key={m.id} value={m.id}>{m.nombre}</option>)}
              </select>
          </div>
          {selectedMuni && (
            <div className="flex items-end gap-2">
              <button onClick={handleDownloadExcel} className="bg-green-600 text-white px-6 py-2 rounded-xl font-black text-[10px] uppercase tracking-widest hover:bg-green-700 flex items-center gap-2 h-9 shadow-lg"><Download size={14} /> Descargar Excel</button>
              <button onClick={handleAddRecinto} className="bg-slate-900 text-white px-6 py-2 rounded-xl font-black text-[10px] uppercase tracking-widest hover:bg-black flex items-center gap-2 h-9 shadow-lg"><PlusCircle size={14} /> Nuevo Recinto</button>
            </div>
          )}
      </div>

      {showSuggestions && <div className="fixed inset-0 z-40 bg-transparent" onClick={() => setShowSuggestions(false)}></div>}

      {/* 3. Recintos */}
      {loading ? (
        <div className="py-20 flex flex-col items-center justify-center text-slate-400 gap-3"><Loader2 size={32} className="animate-spin text-red-700" /><p className="text-[10px] font-black uppercase">Actualizando...</p></div>
      ) : !selectedMuni ? (
        <div className="py-24 flex flex-col items-center justify-center border-2 border-dashed border-slate-100 rounded-3xl text-slate-200 bg-slate-50/20"><Landmark size={64} className="opacity-10" /></div>
      ) : (
        <div className="space-y-10">
          {recintos.map((recinto) => (
            <div key={recinto.id} className="space-y-4">
              <RecintoHeaderComp 
                recinto={recinto} 
                onRefresh={loadRecintosData} 
                onAddMesa={() => handleAddMesa(recinto.id, recinto.mesas[recinto.mesas.length-1]?.numero || '0')}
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
    </div>
  )
}

function RecintoHeaderComp({ recinto, onRefresh, onAddMesa, onDelete }: any) {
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
    await onRefresh()
    setLoading(false)
  }

  return (
    <div className="flex items-center justify-between gap-4 px-2">
      <div className="flex items-center gap-4 flex-1">
        <div className="w-12 h-12 bg-red-600 text-white rounded-2xl flex items-center justify-center font-black text-xl shadow-lg ring-4 ring-white shrink-0">{valNombre[0]}</div>
        <div className="space-y-1 flex-1">
          <div className="flex items-center gap-2 group/title">
             <input 
               value={valNombre}
               onChange={e => setValNombre(e.target.value)}
               className="text-lg font-black text-slate-900 uppercase tracking-tighter bg-transparent border-none p-0 focus:ring-0 outline-none w-full hover:bg-slate-50 transition-colors"
               placeholder="Nombre del recinto..."
             />
             <Edit2 size={12} className="text-slate-200 group-hover/title:text-slate-400 shrink-0" />
          </div>
          <div className="flex items-center gap-2 bg-slate-100 px-2 py-0.5 rounded-lg border border-slate-200 w-fit">
             <span className="text-[8px] font-black text-slate-400 uppercase tracking-widest">Localidad:</span>
             <input 
               value={valLocalidad}
               onChange={e => setValLocalidad(e.target.value)}
               className="text-[10px] font-black text-red-600 uppercase bg-transparent border-none p-0 focus:ring-0 outline-none w-32 md:w-48"
               placeholder="Ingresar..."
             />
          </div>
        </div>
        
        {/* BOTON GUARDAR CABECERA (VISUAL) */}
        {hasChanges && (
          <button 
            onClick={handleSaveHeader}
            className="flex items-center gap-2 bg-red-600 text-white px-3 py-1.5 rounded-lg font-black text-[9px] uppercase shadow-lg animate-bounce"
          >
            {loading ? <Loader2 size={10} className="animate-spin" /> : <Save size={12} />}
            Guardar Cambios
          </button>
        )}
      </div>

      <div className="flex items-center gap-3">
         <div className="text-right hidden sm:block">
            <div className="text-[8px] font-black text-slate-400 uppercase mb-0.5 whitespace-nowrap">Potencial</div>
            <div className="text-xl font-black text-slate-800 leading-none">{recinto.mesas.length} <span className="text-[10px] text-slate-400">M</span></div>
         </div>
         <div className="flex gap-1">
            <button onClick={onAddMesa} className="bg-slate-900 text-white p-2.5 rounded-xl hover:bg-black transition-all shadow-md"><Plus size={16} /></button>
            <button onClick={onDelete} className="bg-slate-100 text-slate-300 p-2.5 rounded-xl hover:bg-red-600 hover:text-white transition-all shadow-sm"><Trash2 size={16} /></button>
         </div>
      </div>
    </div>
  )
}

function RecordRow({ item, onSave, onDelete, isSaving }: { item: any, onSave: (data: any) => void, onDelete?: () => void, isSaving: boolean }) {
  const [formData, setFormData] = useState({ ci: item.data?.ci || '', nombre: item.data?.nombre || '', apellido: item.data?.apellido_paterno || '', telefono: item.data?.telefono || '' })
  useEffect(() => { setFormData({ ci: item.data?.ci || '', nombre: item.data?.nombre || '', apellido: item.data?.apellido_paterno || '', telefono: item.data?.telefono || '' }) }, [item.data])
  const hasChanges = formData.ci !== (item.data?.ci || '') || formData.nombre !== (item.data?.nombre || '') || formData.apellido !== (item.data?.apellido_paterno || '') || formData.telefono !== (item.data?.telefono || '')
  return (
    <tr className={`${item.cargo === 'JEFE DE RECINTO' ? 'bg-red-50/20' : 'hover:bg-slate-50/50'} transition-all group`}>
      <td className="py-3 px-6"><div className={`w-8 h-8 rounded-lg flex items-center justify-center font-black text-[10px] ${item.cargo === 'JEFE DE RECINTO' ? 'bg-slate-900 text-white' : 'bg-slate-100 text-slate-600'}`}>{item.numero}</div></td>
      <td className="py-3 px-4"><span className={`text-[8px] font-black uppercase px-2 py-1 rounded-md border tracking-wider flex items-center justify-center w-fit ${item.cargo === 'JEFE DE RECINTO' ? 'bg-red-600 border-red-700 text-white' : 'bg-white border-slate-200 text-slate-400'}`}>{item.cargo}</span></td>
      <td className="py-2 px-1"><input value={formData.ci} onChange={e => setFormData({ ...formData, ci: e.target.value })} placeholder="C.I." className="w-full bg-slate-50/50 border border-slate-200 rounded-lg py-1.5 px-3 text-[10px] font-black uppercase focus:bg-white focus:ring-2 focus:ring-red-600 outline-none" /></td>
      <td className="py-2 px-1"><input value={formData.nombre} onChange={e => setFormData({ ...formData, nombre: e.target.value })} placeholder="Nombres..." className="w-full bg-slate-50/50 border border-slate-200 rounded-lg py-1.5 px-3 text-[10px] font-black uppercase focus:bg-white focus:ring-2 focus:ring-red-600 outline-none" /></td>
      <td className="py-2 px-1"><input value={formData.apellido} onChange={e => setFormData({ ...formData, apellido: e.target.value })} placeholder="Apellidos..." className="w-full bg-slate-50/50 border border-slate-200 rounded-lg py-1.5 px-3 text-[10px] font-black uppercase focus:bg-white focus:ring-2 focus:ring-red-600 outline-none" /></td>
      <td className="py-2 px-1"><input value={formData.telefono} onChange={e => setFormData({ ...formData, telefono: e.target.value })} placeholder="Celular" className="w-full bg-slate-50/50 border border-slate-200 rounded-lg py-1.5 px-3 text-[10px] font-black focus:ring-2 focus:ring-red-600 outline-none" /></td>
      <td className="py-3 px-6 text-right flex items-center justify-end gap-2">
        <button onClick={() => onSave(formData)} disabled={!hasChanges || isSaving || !formData.ci} className={`w-8 h-8 flex items-center justify-center rounded-lg transition-all shadow-md ${hasChanges ? 'bg-red-600 text-white hover:scale-110 active:scale-90' : 'bg-slate-50 text-slate-200 pointer-events-none'}`}>{isSaving ? <Loader2 size={12} className="animate-spin" /> : <Save size={14} />}</button>
        {onDelete && <button onClick={onDelete} className="w-8 h-8 flex items-center justify-center rounded-lg text-slate-200 hover:text-red-600 transition-all opacity-0 group-hover:opacity-100"><Trash2 size={12} /></button>}
      </td>
    </tr>
  )
}
