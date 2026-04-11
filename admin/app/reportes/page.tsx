'use client'

import { useState, useEffect } from 'react'
import { supabase } from '@/lib/supabase'
import { 
  MapPin, 
  Search, 
  Users,
  Vote,
  PieChart as PieIcon,
  BarChart as BarIcon,
  ArrowLeft,
  RotateCcw,
  FileText,
  TrendingUp,
  AlertTriangle,
  ChevronRight
} from 'lucide-react'
import { 
  BarChart, 
  Bar, 
  XAxis, 
  YAxis, 
  CartesianGrid, 
  Tooltip as ReTooltip, 
  ResponsiveContainer, 
  PieChart, 
  Pie, 
  Cell,
  Legend
} from 'recharts'

const COLORS_PIE = ['#f5c518', '#e63946', '#94a3b8', '#6366f1']

export default function ReportesPage() {
  const [municipios, setMunicipios] = useState<any[]>([])
  const [recintos, setRecintos] = useState<any[]>([])
  const [selectedMuni, setSelectedMuni] = useState<string>('')
  const [selectedRecinto, setSelectedRecinto] = useState<string>('')
  const [stats, setStats] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [mounted, setMounted] = useState(false)

  // Cargar lista de municipios al iniciar
  useEffect(() => {
    setMounted(true)
    const fetchInitialData = async () => {
      const { data } = await supabase.from('municipios').select('id, nombre').order('nombre')
      if (data) setMunicipios(data)
      
      const params = new URLSearchParams(window.location.search)
      const muniName = params.get('municipio')
      if (muniName && data) {
        const found = data.find((m: any) => m.nombre.toLowerCase().includes(muniName.toLowerCase()))
        if (found) setSelectedMuni(found.id.toString())
      }
    }
    fetchInitialData()
  }, [])

  // Cargar recintos cuando cambia el municipio
  useEffect(() => {
    const fetchRecintos = async () => {
      if (!selectedMuni) {
        setRecintos([])
        setSelectedRecinto('')
        return
      }
      const { data } = await supabase
        .from('recintos')
        .select('id, nombre')
        .eq('municipio_id', selectedMuni)
        .order('nombre')
      if (data) setRecintos(data)
    }
    fetchRecintos()
  }, [selectedMuni])

  const fetchDetailedStats = async () => {
    setLoading(true)
    let statsQuery: any;
    let militantesQuery: any;
    
    const muniId = selectedMuni ? parseInt(selectedMuni) : null;
    const recintoId = selectedRecinto ? parseInt(selectedRecinto) : null;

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
    
    // Si no hay datos (ej. municipio nuevo sin mesas), seteamos a cero
    const defaultData = statsRes.data || {
      mesas_reportadas: 0,
      total_mesas: 0,
      total_jachajakisa: 0,
      total_patria: 0,
      total_blancos: 0,
      total_nulos: 0,
      total_votos: 0
    };

    setStats({
      total_militantes: militantesRes.count || 0,
      mesas_reportadas: defaultData.mesas_reportadas || 0,
      total_mesas: defaultData.total_mesas || 0,
      votos_jach: defaultData.total_jachajakisa || 0,
      votos_patria: defaultData.total_patria || 0,
      votos_blancos: defaultData.total_blancos || 0,
      votos_nulos: defaultData.total_nulos || 0,
      total_votos: defaultData.total_votos || 0,
      nombre: recintoId ? (statsRes.data?.recinto || 'Recinto') : (muniId ? (statsRes.data?.municipio || 'Municipio') : 'Todo el Departamento')
    })
    
    setLoading(false)
  }

  useEffect(() => {
    fetchDetailedStats()

    const channel = supabase
      .channel('reports_voters_realtime_v2')
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: 'resultados_mesa' },
        () => fetchDetailedStats()
      )
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: 'militantes' },
        () => fetchDetailedStats()
      )
      .subscribe()

    return () => {
      supabase.removeChannel(channel)
    }
  }, [selectedMuni, selectedRecinto])

  const totalVotosValidos = (stats?.votos_jach || 0) + (stats?.votos_patria || 0)
  const pctJach = totalVotosValidos > 0 ? ((stats?.votos_jach / totalVotosValidos) * 100).toFixed(1) : '0.0'
  const pctPatria = totalVotosValidos > 0 ? ((stats?.votos_patria / totalVotosValidos) * 100).toFixed(1) : '0.0'
  const pctReportado = (stats?.total_mesas || 0) > 0 ? ((stats?.mesas_reportadas / stats?.total_mesas) * 100).toFixed(1) : '0.0'

  const chartData = [
    { name: 'JACHAJAKISA', votos: stats?.votos_jach || 0, color: '#f5c518' },
    { name: 'PATRIA-ORURO', votos: stats?.votos_patria || 0, color: '#dc2626' },
  ]

  const pieData = [
    { name: 'JACHA', value: stats?.votos_jach || 1, color: '#f5c518' },
    { name: 'PATRIA', value: stats?.votos_patria || 0, color: '#dc2626' },
    { name: 'Blancos', value: stats?.votos_blancos || 0, color: '#94a3b8' },
    { name: 'Nulos', value: stats?.votos_nulos || 0, color: '#64748b' },
  ].filter(d => d.value > 0 || (d.name === 'JACHA' && stats?.votos_jach === 0))

  if (!mounted) return <div className="flex items-center justify-center min-h-screen">Cargando reportes...</div>

  return (
    <div className="space-y-6 max-w-7xl mx-auto p-4 md:p-8 min-h-screen bg-slate-50/50">
      {/* Header */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div className="flex items-center gap-4">
          <button 
            onClick={() => window.location.href = '/dashboard'}
            className="p-2.5 bg-white border border-slate-200 rounded-xl hover:shadow-md transition-all text-slate-600"
          >
            <ArrowLeft size={20} />
          </button>
          <div>
            <h1 className="text-2xl font-black tracking-tight text-slate-800 uppercase">
              Reportes Detallados
            </h1>
            <p className="text-xs font-bold text-slate-400 uppercase tracking-widest flex items-center gap-2">
              <MapPin size={12} className="text-blue-500" />
              {stats?.nombre}
            </p>
          </div>
        </div>
        <div className="flex gap-2">
           <button 
            onClick={fetchDetailedStats} 
            disabled={loading}
            className="p-2.5 bg-white border border-slate-200 rounded-xl hover:bg-slate-50 transition-all text-slate-600 shadow-sm disabled:opacity-50"
           >
             <RotateCcw size={20} className={loading ? 'animate-spin' : ''} />
           </button>
           <button className="flex items-center gap-2 px-6 py-2.5 bg-slate-900 text-white rounded-xl font-bold text-xs uppercase tracking-widest hover:bg-black transition-all shadow-xl shadow-slate-200">
             <FileText size={16} />
             Exportar
           </button>
        </div>
      </div>

      {/* Selectores Premium */}
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6 bg-white p-6 rounded-[2rem] border border-slate-100 shadow-xl shadow-slate-200/50">
        <div className="space-y-3">
          <div className="flex items-center justify-between px-1">
            <label className="text-[10px] font-black uppercase tracking-widest text-slate-400">Municipio</label>
            {selectedMuni && <span className="text-[10px] bg-blue-50 text-blue-600 px-2 py-0.5 rounded-full font-bold">Seleccionado</span>}
          </div>
          <div className="relative group">
            <Search className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400 group-focus-within:text-blue-600 transition-colors" size={18} />
            <select
              value={selectedMuni}
              onChange={(e) => {
                setSelectedMuni(e.target.value)
                setSelectedRecinto('')
              }}
              className="w-full pl-12 pr-4 py-4 bg-slate-50 border-2 border-slate-50 rounded-2xl text-base font-bold focus:ring-0 focus:border-blue-600 focus:bg-white outline-none appearance-none cursor-pointer transition-all shadow-inner"
            >
              <option value="">Todo el Departamento</option>
              {municipios.map((m: any) => (
                <option key={m.id} value={m.id}>{m.nombre}</option>
              ))}
            </select>
            <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
              <ChevronRight size={18} className="text-slate-400 rotate-90" />
            </div>
          </div>
        </div>

        <div className="space-y-3">
          <div className="flex items-center justify-between px-1">
            <label className="text-[10px] font-black uppercase tracking-widest text-slate-400">Recinto Electoral</label>
            {selectedRecinto && <span className="text-[10px] bg-green-50 text-green-600 px-2 py-0.5 rounded-full font-bold">Seleccionado</span>}
          </div>
          <div className="relative group">
            <MapPin className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-400 group-focus-within:text-green-600 transition-colors" size={18} />
            <select
              value={selectedRecinto}
              onChange={(e) => setSelectedRecinto(e.target.value)}
              disabled={!selectedMuni}
              className="w-full pl-12 pr-4 py-4 bg-slate-50 border-2 border-slate-50 rounded-2xl text-base font-bold focus:ring-0 focus:border-green-600 focus:bg-white outline-none appearance-none cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed transition-all shadow-inner"
            >
              <option value="">{selectedMuni ? 'Todos los Recintos' : 'Seleccione un municipio'}</option>
              {recintos.map((r: any) => (
                <option key={r.id} value={r.id}>{r.nombre}</option>
              ))}
            </select>
            <div className="absolute right-4 top-1/2 -translate-y-1/2 pointer-events-none">
              <ChevronRight size={18} className="text-slate-400 rotate-90" />
            </div>
          </div>
        </div>
      </div>

      {/* KPIs Locales */}
      <div className="grid grid-cols-2 lg:grid-cols-5 gap-3 md:gap-4">
        {[
          { 
            icon: Users, 
            label: 'Militantes', 
            value: stats?.total_militantes.toLocaleString(), 
            sub: 'Registrados',
            bg: 'bg-purple-600' 
          },
          { 
            icon: Vote, 
            label: 'Cobertura', 
            value: `${stats?.mesas_reportadas}/${stats?.total_mesas}`, 
            sub: `${pctReportado}% Actas`,
            bg: 'bg-indigo-600',
            progress: pctReportado
          },
          { 
            icon: TrendingUp, 
            label: 'JACHAJAKISA', 
            value: stats?.votos_jach.toLocaleString(), 
            sub: `${pctJach}% Votos`,
            bg: 'bg-yellow-500' 
          },
          { 
            icon: TrendingUp, 
            label: 'PATRIA', 
            value: stats?.votos_patria.toLocaleString(), 
            sub: `${pctPatria}% Votos`,
            bg: 'bg-red-600' 
          },
          { 
            icon: AlertTriangle, 
            label: 'Inválidos', 
            value: (Number(stats?.votos_blancos) + Number(stats?.votos_nulos)).toLocaleString(), 
            sub: `B:${stats?.votos_blancos} N:${stats?.votos_nulos}`,
            bg: 'bg-slate-800' 
          }
        ].map((kpi, i) => (
          <div key={i} className="bg-white p-5 rounded-[2rem] border border-slate-100 shadow-sm flex flex-col justify-between group hover:scale-[1.02] transition-all">
            <div className={`w-10 h-10 ${kpi.bg} text-white rounded-2xl flex items-center justify-center mb-4 shadow-lg shadow-${kpi.bg.split('-')[1]}-200`}>
              <kpi.icon size={20} />
            </div>
            <div>
              <div className="text-2xl font-black text-slate-800 leading-none">{loading ? '...' : kpi.value}</div>
              <div className="text-[10px] font-black text-slate-400 uppercase tracking-wider mt-1">{kpi.label}</div>
              <div className="text-[9px] font-bold text-slate-500 mt-0.5">{kpi.sub}</div>
              {kpi.progress && (
                <div className="mt-3 h-1 bg-slate-100 rounded-full overflow-hidden">
                  <div className="h-full bg-indigo-500 transition-all duration-700" style={{ width: `${kpi.progress}%` }}></div>
                </div>
              )}
            </div>
          </div>
        ))}
      </div>

      {/* Visualización */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 pb-20">
        <div className="bg-white p-8 rounded-[2.5rem] border border-slate-100 shadow-xl shadow-slate-100 h-[450px]">
          <div className="flex justify-between items-center mb-10">
            <h3 className="text-xs font-black text-slate-400 uppercase tracking-[0.2em] flex items-center gap-2">
              <BarIcon size={16} className="text-blue-500" />
              Tendencia de Votación
            </h3>
            <div className="flex items-center gap-4 text-[10px] font-bold">
              <div className="flex items-center gap-1.5"><div className="w-2 h-2 rounded-full bg-yellow-500"></div> JACHA</div>
              <div className="flex items-center gap-1.5"><div className="w-2 h-2 rounded-full bg-red-600"></div> PATRIA</div>
            </div>
          </div>
          <div className="h-72">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={chartData} margin={{ top: 0, right: 0, left: -40, bottom: 0 }}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#f1f5f9" />
                <XAxis dataKey="name" axisLine={false} tickLine={false} tick={{ fontSize: 9, fontWeight: 800, fill: '#94a3b8' }} hide />
                <YAxis axisLine={false} tickLine={false} tick={{ fontSize: 10, fontWeight: 700, fill: '#cbd5e1' }} />
                <ReTooltip 
                  cursor={{ fill: '#f8fafc' }} 
                  contentStyle={{ borderRadius: '16px', border: 'none', boxShadow: '0 20px 25px -5px rgb(0 0 0 / 0.1)', padding: '12px' }} 
                />
                <Bar dataKey="votos" radius={[12, 12, 12, 12]} barSize={50}>
                  {chartData.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.color} />
                  ))}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          </div>
        </div>

        <div className="bg-white p-8 rounded-[2.5rem] border border-slate-100 shadow-xl shadow-slate-100 h-[450px]">
          <h3 className="text-sm font-black text-slate-800 uppercase tracking-widest mb-10 flex items-center gap-2">
            <PieIcon size={18} className="text-orange-500" />
            Composición
          </h3>
          <div className="h-72">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie
                  data={pieData}
                  cx="50%"
                  cy="50%"
                  innerRadius={70}
                  outerRadius={100}
                  paddingAngle={10}
                  dataKey="value"
                  animationBegin={0}
                  animationDuration={1000}
                >
                  {pieData.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.color} stroke="none" />
                  ))}
                </Pie>
                <Legend 
                  verticalAlign="bottom" 
                  iconType="circle"
                  formatter={(value) => <span className="text-[10px] font-black text-slate-500 uppercase tracking-tighter ml-2">{value}</span>}
                />
                <ReTooltip 
                  contentStyle={{ borderRadius: '16px', border: 'none', boxShadow: '0 20px 25px -5px rgb(0 0 0 / 0.1)' }}
                />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>
    </div>
  )
}
