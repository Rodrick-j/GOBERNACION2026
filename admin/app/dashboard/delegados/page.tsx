'use client'
import { useEffect, useState, useCallback, useMemo } from 'react'
import { appCache, supabase } from '@/lib/supabase'
import {
  ClipboardList, Search, TrendingUp, AlertCircle,
  CheckCircle, Loader2, Download, Building, Users,
  Edit2, X, Save, Plus, MapPin, Shield
} from 'lucide-react'

// Util function for percentage
const calcPercent = (part: number, total: number) => {
  if (!total) return 0
  return Math.min(100, Math.round((part / total) * 100))
}

export default function DelegadosPage() {
  const [loading, setLoading] = useState(true)
  const [search, setSearch] = useState('')
  const [filterMunicipio, setFilterMunicipio] = useState('')
  const [filterJefe, setFilterJefe] = useState('all') // 'all', 'with', 'without'
  
  const [recintos, setRecintos] = useState<any[]>([])
  const [municipios, setMunicipios] = useState<string[]>([])
  
  const [editingRecinto, setEditingRecinto] = useState<any>(null)
  const [editMesasCount, setEditMesasCount] = useState<number>(0)
  const [savingMesas, setSavingMesas] = useState(false)

  // Management Modal (Assigning People)
  const [managingRecinto, setManagingRecinto] = useState<any>(null)
  const [recintoMesas, setRecintoMesas] = useState<any[]>([])
  const [militanteSearch, setMilitanteSearch] = useState('')
  const [availableMilitantes, setAvailableMilitantes] = useState<any[]>([])
  const [loadingManagement, setLoadingManagement] = useState(false)
  const [assigningToMesa, setAssigningToMesa] = useState<number | null>(null)

  // Nuevo Recinto Modal
  const [showNewRecintoModal, setShowNewRecintoModal] = useState(false)
  const [locationsDB, setLocationsDB] = useState<any[]>([])
  const [newRecintoForm, setNewRecintoForm] = useState({
    nombre: '',
    provincia_id: '',
    municipio_id: '',
    zona_id: '',
    distrito: '',
    mesas: 1
  })
  const [savingRecinto, setSavingRecinto] = useState(false)
  const [locationProvincias, setLocationProvincias] = useState<any[]>([])
  const [locationMunicipios, setLocationMunicipios] = useState<any[]>([])
  const [locationZonas, setLocationZonas] = useState<any[]>([])
  
  // Stats inicializados con caché si existe
  const [stats, setStats] = useState(appCache.delegadosStats || {
    totalRecintos: 0,
    totalMesas: 0,
    totalDelegados: 0,
    coberturaGlobal: 0
  })

  const fetchData = useCallback(async () => {
    // Si ya tenemos estadísticas en caché, no mostramos el loader principal
    if (!appCache.delegadosStats) setLoading(true)
    
    // 1. Fetch recintos details
    const { data: recintosData, error } = await supabase
      .from('recintos')
      .select(`
        id, nombre,
        zonas (
          municipios (
            nombre,
            provincias (nombre)
          )
        ),
        mesas:mesas(count)
      `)
      .order('nombre')

    if (error) {
      console.error('Error fetching data:', error)
      setLoading(false)
      return
    }

    // 2. Fetch all militants who HAVE a mesa_id (to count real delegates)
    const { data: delegatesData } = await supabase
      .from('militantes')
      .select('recinto_id')
      .not('mesa_id', 'is', null)

    const delegatesCountMap = (delegatesData || []).reduce((acc: any, curr: any) => {
      acc[curr.recinto_id] = (acc[curr.recinto_id] || 0) + 1
      return acc
    }, {})

    // 3. Fetch Jefes de Recinto
    const { data: jefesData } = await supabase
      .from('militantes')
      .select('id, nombre, recinto_id')
      .eq('cargo_interno', 'JEFE DE RECINTO')

    const jefesMap = (jefesData || []).reduce((acc: any, curr: any) => {
      acc[curr.recinto_id] = curr
      return acc
    }, {})

    const rc = recintosData || []
    let tMesas = 0
    let tDelegados = 0

    const processedRecintos = rc.map((r: any) => {
      const muni = r.zonas?.municipios?.nombre || 'Desconocido'
      const prov = r.zonas?.municipios?.provincias?.nombre || 'Desconocido'
      
      const mesasCount = Array.isArray(r.mesas) ? r.mesas[0]?.count || 0 : (r.mesas as unknown as {count:number})?.count || r.mesas || 0
      
      // Contar solo delegados reales (los que tienen mesa_id)
      const delegadosCount = delegatesCountMap[r.id] || 0
      
      tMesas += mesasCount
      tDelegados += delegadosCount

      const cobertura = calcPercent(delegadosCount, mesasCount)

      return {
        id: r.id,
        nombre: r.nombre,
        municipio: muni,
        provincia: prov,
        mesas: mesasCount,
        delegados: delegadosCount,
        cobertura: cobertura,
        jefe: jefesMap[r.id] || null
      }
    })

    setRecintos(processedRecintos)
    
    const uniqueMunis = (Array.from(new Set(processedRecintos.map((i: any) => i.municipio))) as string[]).filter(Boolean).sort()
    setMunicipios(uniqueMunis)

    const finalStats = {
      totalRecintos: rc.length,
      totalMesas: tMesas,
      totalDelegados: tDelegados,
      coberturaGlobal: calcPercent(tDelegados, tMesas)
    }

    setStats(finalStats)
    appCache.delegadosStats = finalStats // Guardamos en caché global
    
    setLoading(false)
  }, [])

  useEffect(() => {
    fetchData()
  }, [fetchData])

  const fetchLocations = async () => {
    // Solo cargar si aún no lo hemos hecho
    if (locationsDB.length > 0) return
    const { data } = await supabase.from('provincias').select('id, nombre, municipios(id, nombre, zonas(id, nombre))')
    if (data) {
      setLocationsDB(data)
      setLocationProvincias(data)
    }
  }

  const openNewRecintoModal = () => {
    fetchLocations()
    setShowNewRecintoModal(true)
    setNewRecintoForm({ nombre: '', provincia_id: '', municipio_id: '', zona_id: '', distrito: '', mesas: 1 })
    setLocationMunicipios([])
    setLocationZonas([])
  }

  const handleCreateRecinto = async () => {
    if (!newRecintoForm.nombre.trim()) {
      alert("Debes ingresar un nombre para el recinto.")
      return
    }

    setSavingRecinto(true)
    try {
      // 1. Crear el Recinto
      const { data: newRecinto, error: recintoError } = await supabase
        .from('recintos')
        .insert({
          nombre: newRecintoForm.nombre.trim(),
          zona_id: newRecintoForm.zona_id ? parseInt(newRecintoForm.zona_id) : null,
          distrito: newRecintoForm.distrito || null
        })
        .select()
        .single()

      if (recintoError) throw recintoError

      // 2. Crear las Mesas correspondientes
      if (newRecintoForm.mesas > 0) {
        const newRows = Array.from({ length: newRecintoForm.mesas }).map((_, i) => ({
          recinto_id: newRecinto.id,
          numero: (i + 1).toString(),
          activa: true
        }))
        const { error: mesasError } = await supabase.from('mesas').insert(newRows)
        if (mesasError) throw mesasError
      }

      await fetchData()
      setShowNewRecintoModal(false)
    } catch (e: any) {
      console.error(e)
      alert("Error al crear recinto: " + e.message)
    } finally {
      setSavingRecinto(false)
    }
  }


  const handleSaveMesas = async () => {
    if (!editingRecinto) return
    setSavingMesas(true)
    
    try {
      const diff = editMesasCount - editingRecinto.mesas
      
      if (diff > 0) {
        // Incrementar mesas: encontrar numero mayor y agregar correlativos
        const { data: currentMesas } = await supabase
          .from('mesas')
          .select('numero')
          .eq('recinto_id', editingRecinto.id)
          
        let maxNum = 0
        if (currentMesas && currentMesas.length > 0) {
           maxNum = Math.max(...currentMesas.map((m: any) => parseInt(m.numero) || 0))
        }
        
        const newRows = Array.from({ length: diff }).map((_, i) => ({
          recinto_id: editingRecinto.id,
          numero: (maxNum + i + 1).toString(),
          activa: true
        }))
        
        await supabase.from('mesas').insert(newRows)
        
      } else if (diff < 0) {
        // Disminuir mesas: borrar las del numero mas alto
        const { data: currentMesas } = await supabase
          .from('mesas')
          .select('id, numero')
          .eq('recinto_id', editingRecinto.id)
          
        if (currentMesas && currentMesas.length > 0) {
           const sorted = currentMesas.sort((a: any, b: any) => (parseInt(b.numero)||0) - (parseInt(a.numero)||0))
           const toDelete = sorted.slice(0, Math.abs(diff)).map((m: any) => m.id)
           await supabase.from('mesas').delete().in('id', toDelete)
        }
      }
      
      await fetchData()
      setEditingRecinto(null)
    } catch (e) {
      console.error(e)
      alert("Error al actualizar mesas. Revisa la consola.")
    } finally {
      setSavingMesas(false)
    }
  }

  // --- LOGIC FOR ASSIGNING DELEGATES ---
  const handleManageDelegados = async (recinto: any) => {
    setManagingRecinto(recinto)
    setLoadingManagement(true)
    setMilitanteSearch('')
    setAvailableMilitantes([])
    setAssigningToMesa(null)

    // Fetch mesas and their assigned militantes
    const { data: mesasData } = await supabase
      .from('mesas')
      .select('id, numero, militantes(id, nombre, apellido_paterno, apellido_materno, ci, cargo_interno)')
      .eq('recinto_id', recinto.id)
      .order('numero')

    // Fetch potential Jefe de Recinto (someone with cargo_interno = 'JEFE DE RECINTO' in this school)
    const { data: jefeData } = await supabase
      .from('militantes')
      .select('id, nombre, apellido_paterno, ci')
      .eq('recinto_id', recinto.id)
      .eq('cargo_interno', 'JEFE DE RECINTO')
      .maybeSingle()

    setRecintoMesas(mesasData || [])
    setManagingRecinto({ ...recinto, jefe: jefeData })
    setLoadingManagement(false)
  }

  const searchMilitantes = async (text: string) => {
    setMilitanteSearch(text)
    if (text.length < 2) {
      setAvailableMilitantes([])
      return
    }

    // Buscar militantes que no tengan mesa asignada O que esten en este recinto
    const { data } = await supabase
      .from('militantes')
      .select('id, nombre, apellido_paterno, ci, mesa_id, recintos(nombre)')
      .or(`nombre.ilike.%${text}%,apellido_paterno.ilike.%${text}%,ci.ilike.%${text}%`)
      .limit(10)

    setAvailableMilitantes(data || [])
  }

  const assignMesaToMilitante = async (militanteId: string, mesaId: number | null) => {
    // Si desasignamos, también borramos el recinto_id para que ya no cuente en la escuela
    // Si asignamos, aseguramos que tenga el recinto_id correcto
    const { error } = await supabase
      .from('militantes')
      .update({ 
        mesa_id: mesaId,
        recinto_id: mesaId === null ? null : managingRecinto.id
      })
      .eq('id', militanteId)

    if (error) {
      alert(`Error al asignar: ${error.message}`)
    } else {
      // Recargar datos localmente
      if (managingRecinto) handleManageDelegados(managingRecinto)
      fetchData() // Actualizar tabla principal
    }
  }

  const setJefeRecinto = async (militanteId: string, isRemoving: boolean = false) => {
    const { error } = await supabase
      .from('militantes')
      .update({ 
          cargo_interno: isRemoving ? null : 'JEFE DE RECINTO',
          recinto_id: isRemoving ? null : managingRecinto.id // Si removemos, borramos el recinto_id
      })
      .eq('id', militanteId)

    if (error) {
      alert(`Error: ${error.message}`)
    } else {
      if (managingRecinto) handleManageDelegados(managingRecinto)
      fetchData()
    }
  }

  const filtered = useMemo(() => {
    return recintos.filter(r => {
      if (search && !r.nombre.toLowerCase().includes(search.toLowerCase()) && !r.municipio.toLowerCase().includes(search.toLowerCase())) return false
      if (filterMunicipio && r.municipio !== filterMunicipio) return false
      if (filterJefe === 'with' && !r.jefe) return false
      if (filterJefe === 'without' && r.jefe) return false
      return true
    })
  }, [recintos, search, filterMunicipio, filterJefe])

  return (
    <div style={{ width: '100%', padding: '0 10px', position: 'relative' }}>
      {/* HEADER TITLE */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24 }}>
        <div>
          <h1 style={{ fontSize: 22, fontWeight: 800, marginBottom: 6 }}>
            <ClipboardList size={22} style={{ display:'inline', verticalAlign:'middle', marginRight:8 }} />
            Delegados de Mesa
          </h1>
          <p style={{ fontSize: 14, color: 'var(--text-secondary)' }}>
            Supervisa la cobertura electoral en todos los recintos del departamento.
          </p>
        </div>
        <button className="btn btn-outline" onClick={() => fetchData()}>
          Actualizar Datos
        </button>
      </div>

      {/* KPI CARDS */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: 16, marginBottom: 24 }}>
        <div className="card stat-card">
          <div className="stat-label">Total Recintos</div>
          <div className="stat-value">{loading ? '--' : stats.totalRecintos.toLocaleString()}</div>
          <div className="stat-icon" style={{ background: 'rgba(255,255,255,0.05)' }}><Building size={20} color="var(--text-secondary)" /></div>
        </div>
        <div className="card stat-card">
          <div className="stat-label">Mesas Habilitadas</div>
          <div className="stat-value">{loading ? '--' : stats.totalMesas.toLocaleString()}</div>
          <div className="stat-icon" style={{ background: 'rgba(59,130,246,0.1)' }}><ClipboardList size={20} color="var(--blue)" /></div>
        </div>
        <div className="card stat-card">
          <div className="stat-label">Delegados Registrados</div>
          <div className="stat-value" style={{ color: 'var(--gold)' }}>{loading ? '--' : stats.totalDelegados.toLocaleString()}</div>
          <div className="stat-icon" style={{ background: 'rgba(245,197,24,0.1)' }}><Users size={20} color="var(--gold)" /></div>
        </div>
        <div className="card stat-card" style={{ border: '1px solid var(--border)' }}>
          <div className="stat-label">Cobertura General</div>
          <div className="stat-value" style={{ color: stats.coberturaGlobal > 80 ? 'var(--green)' : 'var(--red)' }}>
            {loading ? '--' : `${stats.coberturaGlobal}%`}
          </div>
          <div className="stat-icon" style={{ background: 'rgba(255,255,255,0.05)' }}><TrendingUp size={20} color="var(--text-secondary)" /></div>
          
          <div style={{ marginTop: 12, height: 4, background: 'var(--bg-secondary)', borderRadius: 2, overflow: 'hidden' }}>
            <div style={{ 
              height: '100%', 
              background: stats.coberturaGlobal > 80 ? 'var(--green)' : 'var(--gold)', 
              width: `${stats.coberturaGlobal}%`,
              transition: 'width 1s ease-in-out'
            }} />
          </div>
        </div>
      </div>

      <div className="card" style={{ padding: 16, marginBottom: 24 }}>
        <div style={{ display: 'flex', gap: 12, alignItems: 'center', flexWrap: 'wrap' }}>
          <div style={{ flex: '1 1 300px', position: 'relative' }}>
            <Search size={16} style={{ position:'absolute', left:12, top:'50%', transform:'translateY(-50%)', color:'var(--text-secondary)' }} />
            <input 
              className="input" 
              style={{ paddingLeft: 38, width: '100%' }} 
              placeholder="Buscar por recinto o región..." 
              value={search} 
              onChange={e => setSearch(e.target.value)} 
            />
          </div>
          <select className="input" style={{ width: 160 }} value={filterMunicipio} onChange={e => setFilterMunicipio(e.target.value)}>
            <option value="">Todos los Municipios</option>
            {municipios.map(m => <option key={m} value={m}>{m}</option>)}
          </select>
          <select className="input" style={{ width: 140 }} value={filterJefe} onChange={e => setFilterJefe(e.target.value)}>
            <option value="all">Mando (Todos)</option>
            <option value="with">Con Jefe</option>
            <option value="without">Sin Jefe</option>
          </select>
          <button className="btn btn-outline" style={{ whiteSpace:'nowrap' }}>
            <Download size={15} /> Exportar Excel
          </button>
          <button className="btn btn-gold" style={{ whiteSpace:'nowrap' }} onClick={openNewRecintoModal}>
            <Plus size={15} /> Nuevo Recinto
          </button>
        </div>
      </div>

      <div className="card" style={{ padding: 0 }}>
        <div className="table-container">
          {loading ? (
            <div style={{ padding: 60, textAlign:'center', color:'var(--text-secondary)' }}>
              <Loader2 size={32} className="animate-spin" style={{ display:'inline', marginBottom: 16 }} />
              <p>Obteniendo recintos y cobertura electoral...</p>
            </div>
          ) : filtered.length === 0 ? (
            <div style={{ padding: 40, textAlign:'center', color:'var(--text-secondary)' }}>
              <AlertCircle size={32} style={{ opacity: 0.3, marginBottom: 12 }} />
              <p>No se encontraron recintos con esos filtros.</p>
            </div>
          ) : (
            <table style={{ minWidth: 800 }}>
              <thead>
                <tr>
                  <th>Recinto Electoral</th>
                  <th>Ubicación</th>
                  <th style={{ textAlign: 'center' }}>Mesas</th>
                  <th style={{ textAlign: 'center' }}>Mando</th>
                  <th style={{ textAlign: 'center' }}>Delegados</th>
                  <th style={{ width: '20%' }}>Estado de Cobertura</th>
                  <th style={{ width: 100, textAlign: 'center' }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map((r, i) => (
                  <tr key={r.id} style={{ animationDelay: `${i * 0.02}s` }} className="fade-in">
                    <td>
                      <div style={{ fontWeight: 600, fontSize: 13, color: 'var(--text-primary)' }}>{r.nombre}</div>
                    </td>
                    <td>
                      <div style={{ fontSize: 13 }}>{r.municipio}</div>
                      <div style={{ fontSize: 11, color: 'var(--text-secondary)' }}>{r.provincia}</div>
                    </td>
                    <td style={{ textAlign: 'center' }}>
                      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 6 }}>
                        <span className="badge badge-gray" style={{ fontSize: 12, padding: '4px 10px' }}>
                          {r.mesas}
                        </span>
                        <button 
                          onClick={() => {
                            setEditingRecinto(r)
                            setEditMesasCount(r.mesas)
                          }}
                          style={{ 
                            background: 'transparent', border: 'none', cursor: 'pointer',
                            color: 'var(--text-secondary)', padding: 4, borderRadius: 4
                          }}
                          onMouseOver={(e) => e.currentTarget.style.background = 'rgba(255,255,255,0.1)'}
                          onMouseOut={(e) => e.currentTarget.style.background = 'transparent'}
                          title="Editar Mesas"
                        >
                          <Edit2 size={13} />
                        </button>
                      </div>
                    </td>
                    <td style={{ textAlign: 'center' }}>
                       {r.jefe ? (
                         <div title={`Jefe: ${r.jefe.nombre}`} style={{ color: 'var(--green)', display: 'flex', justifyContent: 'center' }}>
                            <Shield size={16} />
                         </div>
                       ) : (
                         <div title="Sin Jefe de Recinto" style={{ color: 'var(--red)', opacity: 0.3, display: 'flex', justifyContent: 'center' }}>
                            <Shield size={16} />
                         </div>
                       )}
                    </td>
                    <td style={{ textAlign: 'center' }}>
                      <button 
                        onClick={() => handleManageDelegados(r)}
                        className={`badge ${r.delegados >= r.mesas ? 'badge-green' : r.delegados > 0 ? 'badge-yellow' : 'badge-red'}`} 
                        style={{ fontSize: 12, padding: '4px 10px', cursor: 'pointer', border: 'none' }}
                      >
                        {r.delegados}
                      </button>
                    </td>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                        <div style={{ flex: 1, height: 6, background: 'rgba(255,255,255,0.05)', borderRadius: 3, overflow: 'hidden' }}>
                          <div style={{ 
                            height: '100%', 
                            background: r.cobertura >= 100 ? 'var(--green)' : r.cobertura > 0 ? 'var(--gold)' : 'var(--red)', 
                            width: `${r.cobertura}%` 
                          }} />
                        </div>
                        <span style={{ 
                          fontSize: 12, 
                          fontWeight: 600, 
                          color: r.cobertura >= 100 ? 'var(--green)' : 'var(--text-secondary)',
                          minWidth: 45,
                          textAlign: 'right'
                        }}>
                          {r.cobertura}%
                        </span>
                        {r.cobertura >= 100 && <CheckCircle size={14} color="var(--green)" />}
                      </div>
                      <div style={{ fontSize: 10, color: 'var(--text-secondary)', marginTop: 4 }}>
                        {r.mesas - r.delegados > 0 
                          ? `Faltan ${r.mesas - r.delegados} delegados mínimo` 
                          : 'Mesas 100% cubiertas'}
                      </div>
                    </td>
                    <td>
                      <div style={{ display: 'flex', justifyContent: 'center' }}>
                        <button 
                          className="btn btn-gold" 
                          style={{ padding: '6px 12px', fontSize: 12, borderRadius: 8, display: 'flex', alignItems: 'center', gap: 6 }}
                          onClick={() => handleManageDelegados(r)}
                        >
                          <Users size={14} /> Gestionar
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>

      {/* MODAL DE EDICIÓN DE MESAS */}
      {editingRecinto && (
        <div style={{
          position: 'fixed', top: 0, left: 0, right: 0, bottom: 0,
          background: 'rgba(0,0,0,0.6)', backdropFilter: 'blur(4px)',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          zIndex: 9999
        }}>
          <div className="card fade-in" style={{ 
            width: 400, maxWidth: '90%', padding: 24,
            boxShadow: '0 20px 25px -5px rgba(0,0,0,0.5)',
            border: '1px solid var(--border)' 
          }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <h3 style={{ fontSize: 18, fontWeight: 700, display: 'flex', alignItems: 'center', gap: 8 }}>
                <Edit2 size={18} color="var(--gold)" />
                Gestionar Mesas
              </h3>
              <button 
                onClick={() => setEditingRecinto(null)}
                style={{ background: 'transparent', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer' }}
              >
                <X size={20} />
              </button>
            </div>
            
            <p style={{ fontSize: 13, color: 'var(--text-secondary)', marginBottom: 20 }}>
              Has seleccionado el recinto <strong style={{color:'var(--text-primary)'}}>{editingRecinto.nombre}</strong>.
            </p>

            <div style={{ background: 'rgba(0,0,0,0.2)', padding: 16, borderRadius: 8, marginBottom: 24, textAlign: 'center' }}>
              <div style={{ fontSize: 12, color: 'var(--text-secondary)', marginBottom: 8 }}>CANTIDAD DE MESAS HABILITADAS</div>
              <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 20 }}>
                <button 
                  onClick={() => setEditMesasCount(Math.max(0, editMesasCount - 1))}
                  style={{ 
                    width: 40, height: 40, borderRadius: '50%', background: 'var(--bg-secondary)', 
                    border: '1px solid var(--border)', color: 'var(--text-primary)', fontSize: 20, cursor: 'pointer'
                  }}
                  disabled={savingMesas}
                >-</button>
                <span style={{ fontSize: 32, fontWeight: 800, color: 'var(--gold)', minWidth: 60 }}>
                  {editMesasCount}
                </span>
                <button 
                  onClick={() => setEditMesasCount(editMesasCount + 1)}
                  style={{ 
                    width: 40, height: 40, borderRadius: '50%', background: 'var(--bg-secondary)', 
                    border: '1px solid var(--border)', color: 'var(--text-primary)', fontSize: 20, cursor: 'pointer'
                  }}
                  disabled={savingMesas}
                >+</button>
              </div>
              
              {editMesasCount < editingRecinto.mesas && (
                <div style={{ fontSize: 11, color: 'var(--red)', marginTop: 12, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 4 }}>
                  <AlertCircle size={12} /> Se eliminarán {editingRecinto.mesas - editMesasCount} mesa(s).
                </div>
              )}
              {editMesasCount > editingRecinto.mesas && (
                <div style={{ fontSize: 11, color: 'var(--green)', marginTop: 12, display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 4 }}>
                  <CheckCircle size={12} /> Se crearán {editMesasCount - editingRecinto.mesas} nueva(s) mesa(s).
                </div>
              )}
            </div>

            <div style={{ display: 'flex', gap: 12 }}>
              <button 
                className="btn btn-outline" 
                style={{ flex: 1 }} 
                onClick={() => setEditingRecinto(null)}
                disabled={savingMesas}
              >
                Cancelar
              </button>
              <button 
                className="btn" 
                style={{ flex: 1, display: 'flex', justifyContent: 'center' }} 
                onClick={handleSaveMesas}
                disabled={savingMesas || editMesasCount === editingRecinto.mesas}
              >
                {savingMesas ? <Loader2 size={16} className="animate-spin" /> : <><Save size={16} /> Guardar</>}
              </button>
            </div>
          </div>
        </div>
      )}

      {/* MODAL DE GESTIÓN DE DELEGADOS (ASIGNACIÓN) */}
      {managingRecinto && (
        <div style={{
          position: 'fixed', top: 0, left: 0, right: 0, bottom: 0,
          background: 'rgba(0,0,0,0.8)', backdropFilter: 'blur(8px)',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          zIndex: 9999, padding: 12
        }}>
          <div className="card shadow-2xl animate-in fade-in zoom-in duration-300" style={{ 
            width: 500, maxWidth: '100%', maxHeight: '92vh', padding: 0,
            overflow: 'hidden', display: 'flex', flexDirection: 'column',
            borderRadius: 24, border: '1px solid rgba(245,197,24,0.3)',
            background: 'var(--bg-card)'
          }}>
            {/* Header Institucional */}
            <div style={{ 
              padding: '24px 20px', 
              background: 'linear-gradient(135deg, #0f172a 0%, #1e293b 100%)',
              borderBottom: '2px solid var(--gold)',
              position: 'relative'
            }}>
              <div className="flex justify-between items-start">
                <div style={{ flex: 1 }}>
                  <div className="flex items-center gap-2 mb-1">
                    <div className="bg-red-600 p-1 rounded-md"><Users size={14} color="white" /></div>
                    <span style={{ fontSize: 10, fontWeight: 900, color: 'var(--gold)', letterSpacing: '0.1em', textTransform: 'uppercase' }}>
                      Estructura Electoral 2026
                    </span>
                  </div>
                  <h3 style={{ fontSize: 18, fontWeight: 900, color: '#fff', lineHeight: 1.2 }}>{managingRecinto.nombre}</h3>
                  <div className="flex items-center gap-2 mt-1">
                    <MapPin size={10} color="var(--text-secondary)" />
                    <span style={{ fontSize: 11, color: 'var(--text-secondary)' }}>{managingRecinto.municipio}, {managingRecinto.provincia}</span>
                  </div>
                </div>
                <button 
                  onClick={() => setManagingRecinto(null)}
                  style={{ background: 'rgba(255,255,255,0.1)', border: 'none', color: 'white', cursor: 'pointer', padding: 8, borderRadius: 12 }}
                >
                  <X size={20} />
                </button>
              </div>
            </div>

            <div style={{ flex: 1, overflowY: 'auto', padding: 20, background: 'var(--bg-secondary)' }}>
              {loadingManagement ? (
                <div style={{ padding: 60, textAlign: 'center' }}>
                    <Loader2 size={32} className="animate-spin" color="var(--gold)" style={{ display:'inline' }} />
                    <p style={{ marginTop: 12, fontSize: 13, color: 'var(--text-secondary)' }}>Sincronizando con padrón...</p>
                </div>
              ) : (
                <div className="space-y-6">
                  {/* SECCIÓN: JEFE DE RECINTO */}
                  <div>
                    <div className="flex items-center justify-between mb-3 px-1">
                        <h4 style={{ fontSize: 11, fontWeight: 900, color: 'var(--text-primary)', textTransform: 'uppercase', letterSpacing: '0.05em' }}>
                            Comandante de Recinto
                        </h4>
                        {!managingRecinto.jefe && <div className="badge badge-red" style={{ fontSize: 9 }}>REQUERIDO</div>}
                    </div>
                    
                    <div style={{ 
                        background: managingRecinto.jefe ? 'linear-gradient(to right, rgba(245,197,24,0.1), transparent)' : 'rgba(255,255,255,0.02)',
                        border: managingRecinto.jefe ? '1px solid rgba(245,197,24,0.3)' : '1px dashed var(--border)',
                        borderRadius: 16, padding: '16px 20px', transition: 'all 0.3s'
                    }}>
                        {managingRecinto.jefe ? (
                        <div className="flex items-center gap-4">
                            <div className="avatar" style={{ width: 48, height: 48, fontSize: 16 }}>
                                {managingRecinto.jefe.nombre?.[0]}{managingRecinto.jefe.apellido_paterno?.[0]}
                            </div>
                            <div style={{ flex: 1 }}>
                                <div style={{ fontSize: 14, fontWeight: 800 }}>{managingRecinto.jefe.nombre} {managingRecinto.jefe.apellido_paterno}</div>
                                <div style={{ fontSize: 11, color: 'var(--gold)', fontWeight: 600, display: 'flex', alignItems: 'center', gap: 4 }}>
                                    <Shield size={10} /> Mando General de Escuela
                                </div>
                                <div style={{ fontSize: 10, color: 'var(--text-secondary)', marginTop: 2 }}>CI: {managingRecinto.jefe.ci}</div>
                            </div>
                            <button 
                                onClick={() => setJefeRecinto(managingRecinto.jefe.id, true)}
                                className="btn btn-outline" style={{ padding: 8, borderRadius: 10, borderColor: 'rgba(230,57,70,0.2)', color: 'var(--red)' }}
                            ><X size={16} /></button>
                        </div>
                        ) : (
                        <div style={{ textAlign: 'center', padding: '10px 0' }}>
                            <p style={{ fontSize: 12, color: 'var(--text-secondary)', marginBottom: 12 }}>No hay un Jefe de Recinto asignado para coordinar este colegio.</p>
                            <button 
                                onClick={() => setAssigningToMesa(-1)}
                                className="btn btn-gold" style={{ width: '100%', borderRadius: 12 }}
                            >
                                <Plus size={16} /> Asignar Comandante
                            </button>
                        </div>
                        )}
                    </div>
                  </div>

                  {/* SECCIÓN: MESAS */}
                  <div>
                    <div className="flex items-center justify-between mb-3 px-1">
                        <h4 style={{ fontSize: 11, fontWeight: 900, color: 'var(--text-primary)', textTransform: 'uppercase', letterSpacing: '0.05em' }}>
                            Delegados por Mesa ({recintoMesas.filter(m => m.militantes?.[0]).length}/{recintoMesas.length})
                        </h4>
                        <div className="flex gap-1">
                            <div style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--green)' }}></div>
                            <div style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--red)' }}></div>
                        </div>
                    </div>

                    <div className="space-y-3">
                        {recintoMesas.map((m: any) => {
                        const delegado = Array.isArray(m.militantes) ? m.militantes[0] : (m.militantes as any)
                        return (
                            <div key={m.id} style={{ 
                                background: 'var(--bg-card)', 
                                borderRadius: 16, 
                                padding: '12px 16px',
                                border: delegado ? '1px solid var(--border)' : '1px solid rgba(230,57,70,0.15)',
                                display: 'flex', alignItems: 'center', gap: 12,
                                transition: 'all 0.2s'
                            }}>
                                <div style={{ 
                                    width: 36, height: 36, borderRadius: 12, 
                                    background: delegado ? 'rgba(46,204,113,0.1)' : 'rgba(230,57,70,0.05)',
                                    color: delegado ? 'var(--green)' : 'var(--red)',
                                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                                    fontSize: 12, fontWeight: 900, flexShrink: 0
                                }}>
                                    {m.numero}
                                </div>
                                <div style={{ flex: 1, overflow: 'hidden' }}>
                                    <div className="flex items-center gap-2">
                                        <span style={{ fontSize: 10, fontWeight: 800, color: 'var(--text-secondary)' }}>MESA</span>
                                    </div>
                                    {delegado ? (
                                    <div style={{ fontSize: 13, fontWeight: 700, color: 'var(--text-primary)', whiteSpace: 'nowrap', textOverflow: 'ellipsis', overflow: 'hidden' }}>
                                        {delegado.nombre} {delegado.apellido_paterno}
                                    </div>
                                    ) : (
                                    <div style={{ fontSize: 11, color: 'rgba(230,57,70,0.6)', fontWeight: 500, fontStyle: 'italic' }}>
                                        Cupo disponible
                                    </div>
                                    )}
                                </div>
                                
                                {delegado ? (
                                    <button 
                                        onClick={() => assignMesaToMilitante(delegado.id, null)}
                                        style={{ background: 'transparent', border: 'none', color: 'var(--text-secondary)', padding: 8, cursor: 'pointer' }}
                                    ><X size={16} /></button>
                                ) : (
                                    <button 
                                        onClick={() => setAssigningToMesa(m.id)}
                                        className="btn btn-outline" style={{ padding: '6px 12px', fontSize: 11, borderRadius: 10, height: 'auto', borderWidth: 1 }}
                                    >Asignar</button>
                                ) }
                            </div>
                        )
                        })}
                    </div>
                  </div>
                </div>
              )}
            </div>

            {/* SECCIÓN DE BÚSQUEDA FLOTANTE (ESTILO POCKET) */}
            {assigningToMesa && (
              <div style={{ 
                position: 'absolute', bottom: 15, right: 15,
                width: 260, maxWidth: '85%',
                background: 'var(--bg-card)', 
                border: '1px solid var(--gold)',
                padding: '6px',
                boxShadow: '0 10px 30px rgba(0,0,0,0.8)',
                zIndex: 100,
                borderRadius: 12,
                animation: 'pocketSlide 0.2s ease-out'
              }}>
                <style>{`
                    @keyframes pocketSlide { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
                `}</style>
                <div className="flex justify-between items-center mb-1 px-1">
                    <span style={{ fontSize: 8, fontWeight: 900, color: 'var(--gold)', textTransform: 'uppercase' }}>
                        {assigningToMesa === -1 ? 'Buscar Jefe' : 'Asignar Mesa'}
                    </span>
                  <button onClick={() => setAssigningToMesa(null)} style={{ background: 'transparent', border: 'none', color: 'var(--text-secondary)', padding: 1, cursor: 'pointer' }}>
                    <X size={10} />
                  </button>
                </div>
                
                <div style={{ position: 'relative', marginBottom: 6 }}>
                  <Search size={10} style={{ position:'absolute', left:8, top:'50%', transform:'translateY(-50%)', color:'var(--gold)', opacity: 0.5 }} />
                  <input 
                    autoFocus
                    className="input" 
                    style={{ paddingLeft: 24, height: 28, borderRadius: 6, fontSize: 11, background: 'rgba(0,0,0,0.4)', border: '1px solid var(--border)' }}
                    placeholder="CI o nombre..." 
                    value={militanteSearch}
                    onChange={e => searchMilitantes(e.target.value)}
                  />
                </div>

                <div className="space-y-0.5 max-h-36 overflow-y-auto pr-1">
                  {availableMilitantes.map(ml => (
                    <div 
                      key={ml.id} 
                      className="p-1 hover:bg-white/5 rounded-md cursor-pointer flex justify-between items-center border border-transparent hover:border-gold/10 transition-all"
                      onClick={() => {
                        if (assigningToMesa === -1) {
                          setJefeRecinto(ml.id)
                        } else {
                          assignMesaToMilitante(ml.id, assigningToMesa)
                        }
                        setAssigningToMesa(null)
                      }}
                    >
                      <div className="flex items-center gap-1.5">
                        <div className="avatar" style={{ width: 18, height: 18, fontSize: 7 }}>{ml.nombre?.[0]}</div>
                        <div style={{ fontSize: 9, fontWeight: 600, color: '#fff', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', maxWidth: 140 }}>
                            {ml.nombre} {ml.apellido_paterno}
                        </div>
                      </div>
                      {!ml.mesa_id && <Plus size={8} color="var(--gold)" />}
                      {ml.mesa_id && <span style={{ fontSize: 6, color: 'var(--red)' }}>X</span>}
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* MODAL NUEVO RECINTO */}
      {showNewRecintoModal && (
        <div style={{
          position: 'fixed', top: 0, left: 0, right: 0, bottom: 0,
          background: 'rgba(0,0,0,0.6)', backdropFilter: 'blur(4px)',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          zIndex: 9999
        }}>
          <div className="card fade-in" style={{ 
            width: 480, maxWidth: '90%', padding: 24,
            boxShadow: '0 20px 25px -5px rgba(0,0,0,0.5)',
            border: '1px solid var(--border)' 
          }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
              <h3 style={{ fontSize: 18, fontWeight: 700, display: 'flex', alignItems: 'center', gap: 8 }}>
                <Building size={18} color="var(--gold)" />
                Crear Nuevo Recinto
              </h3>
              <button 
                onClick={() => setShowNewRecintoModal(false)}
                style={{ background: 'transparent', border: 'none', color: 'var(--text-secondary)', cursor: 'pointer' }}
              >
                <X size={20} />
              </button>
            </div>
            
            <p style={{ fontSize: 13, color: 'var(--text-secondary)', marginBottom: 20 }}>
               Asegúrate de asignar correctamente la ubicación geográfica del recinto para los reportes electorales.
            </p>

            <div className="space-y-4">
              <div>
                <label style={{ display: 'block', fontSize: 12, marginBottom: 4, color: 'var(--text-secondary)' }}>Provincia *</label>
                <select className="input" style={{ width: '100%' }} value={newRecintoForm.provincia_id} onChange={(e) => {
                  const pId = e.target.value;
                  setNewRecintoForm({...newRecintoForm, provincia_id: pId, municipio_id: '', zona_id: ''})
                  const prov = locationsDB.find(p => p.id.toString() === pId)
                  setLocationMunicipios(prov?.municipios || [])
                  setLocationZonas([])
                }}>
                  <option value="">-- Seleccionar Provincia --</option>
                  {locationProvincias.map(p => (
                    <option key={p.id} value={p.id}>{p.nombre}</option>
                  ))}
                </select>
              </div>

              <div>
                <label style={{ display: 'block', fontSize: 12, marginBottom: 4, color: 'var(--text-secondary)' }}>Municipio *</label>
                <select className="input" style={{ width: '100%' }} value={newRecintoForm.municipio_id} disabled={!newRecintoForm.provincia_id} onChange={(e) => {
                  const mId = e.target.value;
                  setNewRecintoForm({...newRecintoForm, municipio_id: mId, zona_id: ''})
                  const muni = locationMunicipios.find(m => m.id.toString() === mId)
                  
                  // Filtrar por Distritos si es Oruro Capital
                  if (muni?.nombre === 'Oruro') {
                    const filteredZonas = (muni?.zonas || []).filter(z => 
                      z.nombre.toUpperCase().startsWith('DISTRITO')
                    ).sort((a, b) => a.nombre.localeCompare(b.nombre))
                    setLocationZonas(filteredZonas)
                    // Auto-seleccionar la primera zona si existe
                    if (filteredZonas.length > 0) {
                      setNewRecintoForm(prev => ({ ...prev, municipio_id: mId, zona_id: filteredZonas[0].id.toString(), distrito: filteredZonas[0].nombre.toUpperCase() }))
                    }
                  } else {
                    const allZonas = muni?.zonas || []
                    setLocationZonas(allZonas)
                    // Auto-seleccionar la primera zona si existe
                    if (allZonas.length > 0) {
                      setNewRecintoForm(prev => ({ ...prev, municipio_id: mId, zona_id: allZonas[0].id.toString() }))
                    }
                  }
                }}>
                  <option value="">-- Seleccionar Municipio --</option>
                  {locationMunicipios.map(m => (
                    <option key={m.id} value={m.id}>{m.nombre}</option>
                  ))}
                </select>
              </div>

              {/* El campo de Zona Geográfica se ha eliminado de la UI por solicitud del usuario */}

              {newRecintoForm.municipio_id && locationMunicipios.find(m => m.id.toString() === newRecintoForm.municipio_id)?.nombre === 'Oruro' && (
                <div>
                  <label style={{ display: 'block', fontSize: 11, marginBottom: 4, color: 'var(--blue)', fontWeight: 800 }}>Distrito Municipal (Opcional)</label>
                  <select 
                    className="input" 
                    style={{ width: '100%', background: 'rgba(59,130,246,0.05)', color: 'var(--blue)', fontWeight: 700 }} 
                    value={newRecintoForm.distrito} 
                    onChange={(e) => {
                      const val = e.target.value;
                      // Intentar encontrar la zona que coincida con el nombre del distrito para habilitar el botón
                      const matchingZona = locationZonas.find(z => z.nombre.toUpperCase() === val.toUpperCase());
                      setNewRecintoForm({
                        ...newRecintoForm, 
                        distrito: val,
                        zona_id: matchingZona ? matchingZona.id.toString() : newRecintoForm.zona_id
                      })
                    }}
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

              <div>
                <label style={{ display: 'block', fontSize: 12, marginBottom: 4, color: 'var(--text-secondary)' }}>Nombre del Recinto *</label>
                <input 
                  type="text" 
                  className="input" 
                  style={{ width: '100%' }} 
                  placeholder="Ej. U.E. Nacional Oruro..."
                  value={newRecintoForm.nombre}
                  onChange={(e) => setNewRecintoForm({...newRecintoForm, nombre: e.target.value})}
                />
              </div>

              <div style={{ background: 'rgba(0,0,0,0.2)', padding: 16, borderRadius: 8, marginTop: 12, textAlign: 'center' }}>
                <div style={{ fontSize: 12, color: 'var(--text-secondary)', marginBottom: 8 }}>MESAS A HABILITAR INICIALMENTE</div>
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 20 }}>
                  <button 
                    onClick={() => setNewRecintoForm({...newRecintoForm, mesas: Math.max(0, newRecintoForm.mesas - 1)})}
                    style={{ 
                      width: 40, height: 40, borderRadius: '50%', background: 'var(--bg-secondary)', 
                      border: '1px solid var(--border)', color: 'var(--text-primary)', fontSize: 20, cursor: 'pointer'
                    }}
                  >-</button>
                  <span style={{ fontSize: 32, fontWeight: 800, color: 'var(--gold)', minWidth: 60 }}>
                    {newRecintoForm.mesas}
                  </span>
                  <button 
                    onClick={() => setNewRecintoForm({...newRecintoForm, mesas: newRecintoForm.mesas + 1})}
                    style={{ 
                      width: 40, height: 40, borderRadius: '50%', background: 'var(--bg-secondary)', 
                      border: '1px solid var(--border)', color: 'var(--text-primary)', fontSize: 20, cursor: 'pointer'
                    }}
                  >+</button>
                </div>
              </div>
            </div>

            <div style={{ display: 'flex', gap: 12, marginTop: 24 }}>
              <button 
                className="btn btn-outline" 
                style={{ flex: 1 }} 
                onClick={() => setShowNewRecintoModal(false)}
                disabled={savingRecinto}
              >
                Cancelar
              </button>
              <button 
                className="btn btn-gold" 
                style={{ flex: 1, display: 'flex', justifyContent: 'center' }} 
                onClick={handleCreateRecinto}
                disabled={savingRecinto || !newRecintoForm.nombre || !newRecintoForm.municipio_id}
              >
                {savingRecinto ? <Loader2 size={16} className="animate-spin" /> : <><Save size={16} /> Crear Recinto</>}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}
