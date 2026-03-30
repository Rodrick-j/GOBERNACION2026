'use client'
import { useEffect, useState, useCallback, useMemo } from 'react'
import { appCache, supabase } from '@/lib/supabase'
import {
  ClipboardList, Search, TrendingUp, AlertCircle,
  CheckCircle, Loader2, Download, Building, Users,
  Edit2, X, Save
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
  
  const [recintos, setRecintos] = useState<any[]>([])
  const [municipios, setMunicipios] = useState<string[]>([])
  
  // Modal State
  const [editingRecinto, setEditingRecinto] = useState<any>(null)
  const [editMesasCount, setEditMesasCount] = useState<number>(0)
  const [savingMesas, setSavingMesas] = useState(false)
  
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
        mesas:mesas(count),
        delegados:militantes(count)
      `)
      .order('nombre')

    if (error) {
      console.error('Error fetching data:', error)
      setLoading(false)
      return
    }

    const rc = recintosData || []
    let tMesas = 0
    let tDelegados = 0

    const processedRecintos = rc.map((r: any) => {
      const muni = r.zonas?.municipios?.nombre || 'Desconocido'
      const prov = r.zonas?.municipios?.provincias?.nombre || 'Desconocido'
      
      const mesasCount = Array.isArray(r.mesas) ? r.mesas[0]?.count || 0 : (r.mesas as unknown as {count:number})?.count || r.mesas || 0
      const delegadosCount = Array.isArray(r.delegados) ? r.delegados[0]?.count || 0 : (r.delegados as unknown as {count:number})?.count || r.delegados || 0
      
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
        cobertura: cobertura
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

  const filtered = useMemo(() => {
    return recintos.filter(r => {
      if (search && !r.nombre.toLowerCase().includes(search.toLowerCase()) && !r.municipio.toLowerCase().includes(search.toLowerCase())) return false
      if (filterMunicipio && r.municipio !== filterMunicipio) return false
      return true
    })
  }, [recintos, search, filterMunicipio])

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
          <button className="btn btn-outline" style={{ whiteSpace:'nowrap' }}>
            <Download size={15} /> Exportar Excel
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
                  <th style={{ textAlign: 'center' }}>Total Mesas</th>
                  <th style={{ textAlign: 'center' }}>Delegados Asignados</th>
                  <th style={{ width: '25%' }}>Estado de Cobertura</th>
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
                      <span className={`badge ${r.delegados >= r.mesas ? 'badge-green' : r.delegados > 0 ? 'badge-yellow' : 'badge-red'}`} style={{ fontSize: 12, padding: '4px 10px' }}>
                        {r.delegados}
                      </span>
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
    </div>
  )
}
