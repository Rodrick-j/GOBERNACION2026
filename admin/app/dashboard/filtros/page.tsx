'use client'
import { useEffect, useState } from 'react'
import { supabase } from '@/lib/supabase'
import { 
  Search, MapPin, ChevronRight, Users, 
  Vote, CheckCircle, TrendingUp, Filter,
  RotateCcw, Activity
} from 'lucide-react'

export default function FiltrosTerritorialesPage() {
  const [municipios, setMunicipios] = useState<any[]>([])
  const [recintos, setRecintos] = useState<any[]>([])
  const [selectedMuni, setSelectedMuni] = useState<string>('')
  const [selectedRecinto, setSelectedRecinto] = useState<string>('')
  const [localStats, setLocalStats] = useState<any>(null)
  const [localLoading, setLocalLoading] = useState(true)
  const [recintosLoading, setRecintosLoading] = useState(false)
  const [mounted, setMounted] = useState(false)

  // Fetch Stats for current selection
  const fetchStats = async (muni: string, rec: string) => {
    setLocalLoading(true)
    try {
      let statsQuery: any;
      let militantesQuery: any;
      
      const muniId = muni ? parseInt(muni) : null;
      const recintoId = rec ? parseInt(rec) : null;

      if (recintoId) {
        statsQuery = supabase.from('resumen_por_recinto').select('*').eq('recinto_id', recintoId).maybeSingle()
        militantesQuery = supabase.from('militantes').select('id', { count: 'exact', head: true }).eq('recinto_id', recintoId)
      } else if (muniId) {
        statsQuery = supabase.from('resumen_por_municipio').select('*').eq('municipio_id', muniId).maybeSingle()
        militantesQuery = supabase.from('militantes').select('id', { count: 'exact', head: true }).eq('municipio_id', muniId)
      } else {
        statsQuery = supabase.from('resumen_global').select('*').maybeSingle()
        militantesQuery = supabase.from('militantes').select('id', { count: 'exact', head: true })
      }

      const [statsRes, militantesRes] = await Promise.all([statsQuery, militantesQuery])
      
      const defaultData = statsRes.data || {
        mesas_reportadas: 0,
        total_mesas: 0,
        total_jachajakisa: 0,
        total_patria: 0,
        total_blancos: 0,
        total_nulos: 0,
        total_no_utilizadas: 0,
        total_votos: 0
      };

      setLocalStats({
        total_militantes: militantesRes.count || 0,
        mesas_reportadas: defaultData.mesas_reportadas || 0,
        total_mesas: defaultData.total_mesas || 0,
        votos_jach: defaultData.total_jachajakisa || 0,
        votos_patria: defaultData.total_patria || 0,
        votos_blancos: defaultData.total_blancos || 0,
        votos_nulos: defaultData.total_nulos || 0,
        votos_no_utilizadas: defaultData.total_no_utilizadas || 0,
        total_votos: defaultData.total_votos || 0,
        nombre: recintoId ? (statsRes.data?.recinto || 'Recinto') : (muniId ? (statsRes.data?.municipio || 'Municipio') : 'Voto Global')
      })
    } catch (err) {
      console.error("Error fetching stats:", err)
    } finally {
      setLocalLoading(false)
    }
  }

  // 1. Initial Load (Municipio list only)
  useEffect(() => {
    setMounted(true)
    const loadMunicipios = async () => {
      const { data } = await supabase.from('municipios').select('id, nombre').order('nombre')
      if (data) setMunicipios(data)
    }
    loadMunicipios()
  }, [])

  // 2. Reaction to Filters & Realtime (Unified)
  useEffect(() => {
    if (!mounted) return
    
    // Cooldown para evitar saturación (5 segundos)
    let timeout: NodeJS.Timeout | null = null;
    const throttledRefetch = () => {
      if (timeout) return;
      fetchStats(selectedMuni, selectedRecinto);
      timeout = setTimeout(() => { timeout = null }, 5000);
    };

    // Load initial or filtered stats
    fetchStats(selectedMuni, selectedRecinto)

    // Load recintos list if muni selected
    if (selectedMuni) {
      setRecintosLoading(true)
      supabase
        .from('recintos')
        .select('id, nombre, zonas!inner(municipio_id)')
        .eq('zonas.municipio_id', selectedMuni)
        .order('nombre')
        .then(({ data, error }) => {
          if (!error) setRecintos(data || [])
          setRecintosLoading(false)
        })
    } else {
      setRecintos([])
    }

    // Subscribe to changes
    const channel = supabase
      .channel(`filtros_realtime_${selectedMuni}_${selectedRecinto}`)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'resultados_mesa' }, throttledRefetch)
      .subscribe()
    
    return () => { 
      if (timeout) clearTimeout(timeout);
      supabase.removeChannel(channel);
    }
  }, [mounted, selectedMuni, selectedRecinto])

  if (!mounted) return null

  const localValidos = (localStats?.votos_jach || 0) + (localStats?.votos_patria || 0)
  const localPctJach = localValidos > 0 ? ((localStats.votos_jach / localValidos) * 100).toFixed(1) : '0.0'
  const localPctPatria = localValidos > 0 ? ((localStats.votos_patria / localValidos) * 100).toFixed(1) : '0.0'
  const localPctCobertura = (localStats?.total_mesas || 0) > 0 ? ((localStats.mesas_reportadas / localStats.total_mesas) * 100).toFixed(1) : '0.0'

  // Render
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, paddingBottom: 80, width: '100%' }}>
      
      {/* Header Premium */}
      <div style={{ 
        display: 'flex', flexDirection: window.innerWidth < 768 ? 'column' : 'row', 
        alignItems: window.innerWidth < 768 ? 'flex-start' : 'center', 
        justifyContent: 'space-between', gap: 16, padding: '32px 40px',
        background: 'linear-gradient(135deg, #0f172a 0%, #1e293b 100%)',
        borderRadius: 40, color: 'white', boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.5)', 
        position: 'relative', overflow: 'hidden', border: '1px solid rgba(255,255,255,0.1)'
      }}>
        <div style={{ position: 'absolute', top: 0, right: 0, padding: 48, opacity: 0.05, pointerEvents: 'none' }}>
            <Filter size={180} />
        </div>
        <div style={{ position: 'relative', zIndex: 10 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 8 }}>
            <div style={{ padding: 10, background: '#2563eb', borderRadius: 12, display: 'flex' }}>
                <Search size={22} />
            </div>
            <h1 style={{ fontSize: 32, fontWeight: 900, letterSpacing: '-0.05em' }}>Consulta Territorial</h1>
          </div>
          <p style={{ color: '#94a3b8', fontWeight: 500, maxWidth: 500, fontSize: 14 }}>
             Buscador inteligente de resultados por Municipio y Recinto. 
             Selecciona una ubicación para auditar los reportes en tiempo real.
          </p>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 12, position: 'relative', zIndex: 10 }}>
            <button 
                onClick={() => { setSelectedMuni(''); setSelectedRecinto('') }}
                className="btn"
                style={{ background: 'rgba(255,255,255,0.1)', border: '1px solid rgba(255,255,255,0.1)', color: 'white', padding: '12px 24px', borderRadius: 16 }}
            >
                <RotateCcw size={16} /> Reiniciar
            </button>
            <div className="badge badge-green" style={{ padding: '8px 16px', fontSize: 11, fontWeight: 900 }}>EN VIVO</div>
        </div>
      </div>

      {/* Selectores Estilo "Card" */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: 16 }}>
        <div className="card" style={{ padding: 24, borderRadius: 32, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <label className="label" style={{ marginLeft: 4 }}>Municipio / Jurisdicción</label>
            <div style={{ position: 'relative' }}>
                <Search style={{ position: 'absolute', left: 16, top: '50%', transform: 'translateY(-50%)', color: '#94a3b8' }} size={18} />
                <select
                    value={selectedMuni}
                    onChange={(e) => { setSelectedMuni(e.target.value); setSelectedRecinto('') }}
                    className="input"
                    style={{ paddingLeft: 48, height: 56, fontSize: 16, fontWeight: 800, borderRadius: 16, background: '#f8fafc' }}
                >
                    <option value="">Todo el Departamento</option>
                    {municipios.map((m: any) => (
                        <option key={m.id} value={m.id}>{m.nombre}</option>
                    ))}
                </select>
            </div>
        </div>

        <div className="card" style={{ padding: 24, borderRadius: 32, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <label className="label" style={{ marginLeft: 4 }}>Recinto Electoral</label>
            <div style={{ position: 'relative' }}>
                <MapPin style={{ position: 'absolute', left: 16, top: '50%', transform: 'translateY(-50%)', color: '#94a3b8' }} size={18} />
                <select
                    value={selectedRecinto}
                    onChange={(e) => setSelectedRecinto(e.target.value)}
                    disabled={!selectedMuni || recintosLoading}
                    className="input"
                    style={{ paddingLeft: 48, height: 56, fontSize: 16, fontWeight: 800, borderRadius: 16, background: '#f8fafc' }}
                >
                    <option value="">{recintosLoading ? 'Cargando...' : (selectedMuni ? 'Todos los Recintos' : 'Elija un municipio')}</option>
                    {recintos.map((r: any) => (
                        <option key={r.id} value={r.id.toString()}>{r.nombre}</option>
                    ))}
                </select>
            </div>
        </div>
      </div>

      {/* Título de Resultados */}
      <div className="flex items-center gap-4 px-2">
        <div className="h-[2px] flex-1 bg-slate-100"></div>
        <div className="px-6 py-2 bg-blue-50 text-blue-700 rounded-full text-xs font-black uppercase tracking-widest shadow-sm ring-1 ring-blue-100">
            {localStats?.nombre || 'General'}
        </div>
        <div className="h-[2px] flex-1 bg-slate-100"></div>
      </div>

      {/* Grid de Métricas */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(200px, 1fr))', gap: 20 }}>
        <div className="card" style={{ padding: 24, borderRadius: 32, position: 'relative' }}>
            <Users size={40} style={{ position: 'absolute', top: 20, right: 20, opacity: 0.1 }} />
            <span className="label">Militantes</span>
            <div style={{ fontSize: 32, fontWeight: 900, color: '#1e293b', letterSpacing: '-0.05em' }}>
                {localLoading ? '...' : (localStats?.total_militantes || 0).toLocaleString()}
            </div>
            <p style={{ fontSize: 11, color: '#94a3b8', fontWeight: 600 }}>Total registrados</p>
        </div>

        <div className="card" style={{ padding: 24, borderRadius: 32, position: 'relative', borderBottom: '6px solid #f5c518' }}>
            <Vote size={40} style={{ position: 'absolute', top: 20, right: 20, opacity: 0.1 }} />
            <span className="label">JACHAJAKISA</span>
            <div style={{ fontSize: 32, fontWeight: 900, color: '#d97706', letterSpacing: '-0.05em' }}>
                {localLoading ? '...' : (localStats?.votos_jach || 0).toLocaleString()}
            </div>
            <div className="badge badge-yellow" style={{ fontSize: 10, fontWeight: 900 }}>{localPctJach}%</div>
        </div>

        <div className="card" style={{ padding: 24, borderRadius: 32, position: 'relative', borderBottom: '6px solid #dc2626' }}>
            <Vote size={40} style={{ position: 'absolute', top: 20, right: 20, opacity: 0.1 }} />
            <span className="label">PATRIA-ORURO</span>
            <div style={{ fontSize: 32, fontWeight: 900, color: '#dc2626', letterSpacing: '-0.05em' }}>
                {localLoading ? '...' : (localStats?.votos_patria || 0).toLocaleString()}
            </div>
            <div className="badge badge-red" style={{ fontSize: 10, fontWeight: 900 }}>{localPctPatria}%</div>
        </div>

        <div className="card" style={{ padding: 24, borderRadius: 32, position: 'relative' }}>
            <CheckCircle size={40} style={{ position: 'absolute', top: 20, right: 20, opacity: 0.1 }} />
            <span className="label">Cobertura</span>
            <div style={{ fontSize: 32, fontWeight: 900, color: '#1e293b', letterSpacing: '-0.05em' }}>
                {localLoading ? '...' : `${localStats?.mesas_reportadas || 0}/${localStats?.total_mesas || 0}`}
            </div>
            <div className="badge badge-blue" style={{ fontSize: 10, fontWeight: 900 }}>{localPctCobertura}% mesas</div>
        </div>
      </div>

      {/* Otras Métricas */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(300px, 1fr))', gap: 20 }}>
        <div className="card" style={{ borderRadius: 40, padding: 32, display: 'flex', alignItems: 'center', justifyContent: 'space-around' }}>
            <div style={{ textAlign: 'center' }}>
                <div style={{ fontSize: 24, fontWeight: 900, color: '#475569' }}>{localLoading ? '...' : (localStats?.votos_blancos || 0).toLocaleString()}</div>
                <div className="label" style={{ fontSize: 10 }}>Blancos</div>
            </div>
            <div style={{ width: 1, height: 40, background: '#e2e8f0' }}></div>
            <div style={{ textAlign: 'center' }}>
                <div style={{ fontSize: 24, fontWeight: 900, color: '#475569' }}>{localLoading ? '...' : (localStats?.votos_nulos || 0).toLocaleString()}</div>
                <div className="label" style={{ fontSize: 10 }}>Nulos</div>
            </div>
            <div style={{ width: 1, height: 40, background: '#e2e8f0' }}></div>
            <div style={{ textAlign: 'center' }}>
                <div style={{ fontSize: 24, fontWeight: 900, color: '#3b82f6' }}>{localLoading ? '...' : (localStats?.votos_no_utilizadas || 0).toLocaleString()}</div>
                <div className="label" style={{ fontSize: 10 }}>No Utilizadas</div>
            </div>
            <div style={{ width: 1, height: 40, background: '#e2e8f0' }}></div>
            <div style={{ textAlign: 'center' }}>
                <div style={{ fontSize: 24, fontWeight: 900, color: '#2563eb' }}>{localLoading ? '...' : (localStats?.total_votos || 0).toLocaleString()}</div>
                <div className="label" style={{ fontSize: 10 }}>Votos Totales</div>
            </div>
        </div>
        
        <div className="card" style={{ borderRadius: 40, padding: 32, display: 'flex', alignItems: 'center', gap: 20 }}>
            <div style={{ padding: 16, background: '#fff7ed', color: '#ea580c', borderRadius: 24 }}>
                <Activity size={32} />
            </div>
            <div>
                <h4 style={{ fontSize: 18, fontWeight: 900, color: '#1e293b', lineHeight: 1 }}>Estado de Carga</h4>
                <p style={{ color: '#64748b', fontWeight: 500, fontSize: 14, marginTop: 4 }}>
                    {localStats?.mesas_reportadas === localStats?.total_mesas && localStats?.total_mesas > 0 
                      ? 'Carga completa en esta jurisdicción.' 
                      : 'Auditando registros entrantes...'}
                </p>
            </div>
        </div>
      </div>

    </div>
  )
}
