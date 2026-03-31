'use client'
import { useEffect, useState } from 'react'
import { supabase } from '@/lib/supabase'
import {
  Users, Vote, TrendingUp, AlertCircle,
  CheckCircle, Clock, Trophy, Zap
} from 'lucide-react'
import {
  AreaChart, Area, XAxis, YAxis, CartesianGrid,
  Tooltip, ResponsiveContainer, PieChart, Pie, Cell, Legend
} from 'recharts'

const COLORS_PIE = ['#f5c518', '#e63946', '#8899bb', '#6366f1']

const mockTimeline = [
  { hora: '08:00', jach: 120, patria: 85 },
  { hora: '09:00', jach: 340, patria: 210 },
  { hora: '10:00', jach: 620, patria: 410 },
  { hora: '11:00', jach: 980, patria: 650 },
  { hora: '12:00', jach: 1450, patria: 920 },
  { hora: '13:00', jach: 1820, patria: 1100 },
  { hora: '14:00', jach: 2240, patria: 1380 },
]

// Cache persistente para navegación instantánea
let CACHE_STATS: any = null;

export default function DashboardPage() {
  const [stats, setStats] = useState(CACHE_STATS || {
    total_militantes: 0,
    mesas_reportadas: 0,
    actas_procesadas: 0,
    total_mesas: 0,
    votos_jach: 0,
    votos_patria: 0,
    votos_blancos: 0,
    votos_nulos: 0,
  })
  const [loading, setLoading] = useState(!CACHE_STATS)
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
    const fetchStats = async () => {
      const [militantesRes, resumenRes, procesadasRes] = await Promise.all([
        supabase.from('militantes').select('id', { count: 'exact', head: true }),
        supabase.from('resumen_global').select('*').single(),
        supabase.from('resultados_mesa').select('id', { count: 'exact', head: true }).eq('estado', 'verificado')
      ])
      const newStats = {
        total_militantes: militantesRes.count ?? 0,
        mesas_reportadas: resumenRes.data?.mesas_reportadas ?? 0,
        actas_procesadas: procesadasRes.count ?? 0,
        total_mesas: resumenRes.data?.total_mesas ?? 0,
        votos_jach: resumenRes.data?.total_jachajakisa ?? 0,
        votos_patria: resumenRes.data?.total_patria ?? 0,
        votos_blancos: resumenRes.data?.total_blancos ?? 0,
        votos_nulos: resumenRes.data?.total_nulos ?? 0,
      }
      setStats(newStats)
      CACHE_STATS = newStats
      setLoading(false)
    }
    fetchStats()
    const interval = setInterval(fetchStats, 30000)
    return () => clearInterval(interval)
  }, [])

  const totalVotos = stats.votos_jach + stats.votos_patria + stats.votos_blancos + stats.votos_nulos
  const pctJach = totalVotos > 0 ? ((stats.votos_jach / (stats.votos_jach + stats.votos_patria)) * 100).toFixed(1) : '0.0'
  const pctPatria = totalVotos > 0 ? ((stats.votos_patria / (stats.votos_jach + stats.votos_patria)) * 100).toFixed(1) : '0.0'
  const pctMesas = stats.total_mesas > 0 ? ((stats.mesas_reportadas / stats.total_mesas) * 100).toFixed(1) : '0.0'

  const pctProcesadas = stats.total_mesas > 0 ? ((stats.actas_procesadas / stats.total_mesas) * 100).toFixed(1) : '0.0'

  const pieData = [
    { name: 'JACHAJAKISA', value: stats.votos_jach || 1 },
    { name: 'PATRIA-ORURO', value: stats.votos_patria || 1 },
    { name: 'Blancos', value: stats.votos_blancos || 0 },
    { name: 'Nulos', value: stats.votos_nulos || 0 },
  ].filter(d => d.value > 0)

  const kpis = [
    {
      label: 'Militantes Registrados',
      value: loading ? '...' : stats.total_militantes.toLocaleString(),
      icon: Users,
      color: '#3b82f6',
      sub: 'Total en el padrón'
    },
    {
      label: 'Mesas Reportadas',
      value: loading ? '...' : `${stats.mesas_reportadas}/${stats.total_mesas}`,
      icon: Vote,
      color: '#2ecc71',
      sub: `${pctMesas}% de cobertura`
    },
    {
      label: 'Actas Procesadas',
      value: loading ? '...' : `${stats.actas_procesadas}/${stats.total_mesas}`,
      icon: CheckCircle,
      color: '#6366f1',
      sub: `${pctProcesadas}% verificadas`
    },
    {
      label: 'JACHAJAKISA',
      value: loading ? '...' : stats.votos_jach.toLocaleString(),
      icon: Trophy,
      color: '#f5c518',
      sub: `${pctJach}% votos válidos`
    },
    {
      label: 'PATRIA-ORURO',
      value: loading ? '...' : stats.votos_patria.toLocaleString(),
      icon: TrendingUp,
      color: '#e63946',
      sub: `${pctPatria}% votos válidos`
    },
  ]

  if (!mounted) return <div style={{ height: '80vh', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--text-secondary)' }}>Cargando panel...</div>

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <div className="flex items-center gap-2 mb-2">
          <Zap size={20} color="var(--gold)" />
          <h1 className="text-xl md:text-2xl font-extrabold">
            Panel de Control — <span className="gradient-text">Elecciones 2026</span>
          </h1>
        </div>
        <p className="text-sm text-slate-500 font-medium">
          Monitoreo en tiempo real · Oruro, Bolivia · Actualización automática cada 30 segundos
        </p>
      </div>

      {/* KPIs Grid */}
      <div className="grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5 gap-3 sm:gap-4">
        {kpis.map((k) => (
          <div key={k.label} className="kpi-card transition-all hover:scale-[1.02] p-3 sm:p-5">
            <div className="flex justify-between items-start mb-2 sm:mb-4">
              <div style={{
                width: 32, height: 32, borderRadius: 8,
                background: `${k.color}18`,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>
                <k.icon size={20} color={k.color} />
              </div>
              <span className="badge badge-green text-[10px]">LIVE</span>
            </div>
            <div className="text-xl sm:text-3xl font-black mb-1 leading-tight" style={{ color: k.color }}>
              {k.value}
            </div>
            <div className="text-[10px] sm:text-sm font-bold text-slate-900 mb-0.5 sm:mb-1">
              {k.label}
            </div>
            <div className="text-[9px] sm:text-xs text-slate-500 font-medium">{k.sub}</div>
          </div>
        ))}
      </div>

      {/* VS Banner - Responsive Flex */}
      <div className="card p-4 md:p-6">
        <div className="flex flex-col md:flex-row items-center justify-between gap-6 md:gap-4">
          <div className="text-center flex-1 w-full">
            <div className="text-xs font-bold text-slate-400 mb-1 tracking-widest uppercase">JACHAJAKISA</div>
            <div className="text-4xl md:text-5xl font-black text-yellow-500 leading-none mb-2">{pctJach}%</div>
            <div className="text-sm font-bold text-slate-500 bg-slate-50 py-1 px-3 rounded-full inline-block">
              {stats.votos_jach.toLocaleString()} votos
            </div>
          </div>
          
          <div className="flex items-center justify-center p-2">
            <div className="w-12 h-12 rounded-full border-2 border-slate-200 flex items-center justify-center text-sm font-black text-slate-400 bg-white shadow-sm">
              VS
            </div>
          </div>
          
          <div className="text-center flex-1 w-full">
            <div className="text-xs font-bold text-slate-400 mb-1 tracking-widest uppercase">PATRIA-ORURO</div>
            <div className="text-4xl md:text-5xl font-black text-red-600 leading-none mb-2">{pctPatria}%</div>
            <div className="text-sm font-bold text-slate-500 bg-slate-50 py-1 px-3 rounded-full inline-block">
              {stats.votos_patria.toLocaleString()} votos
            </div>
          </div>
        </div>

        {/* Progress bar */}
        <div className="mt-8">
          <div className="flex h-3 rounded-full overflow-hidden bg-slate-100 p-0.5 border border-slate-200">
            <div className="rounded-full transition-all duration-1000 shadow-sm" style={{
              width: `${pctJach}%`,
              background: 'linear-gradient(90deg, #f5c518, #eab308)'
            }} />
            <div className="flex-1 rounded-full bg-red-600 shadow-sm transition-all duration-1000" style={{
              background: 'linear-gradient(90deg, #dc2626, #b91c1c)'
            }} />
          </div>
          <div className="flex flex-wrap justify-between gap-2 mt-3 text-[10px] sm:text-xs font-black text-slate-500 uppercase tracking-tighter">
            <span className="bg-slate-50 px-2 py-1 rounded-md border border-slate-100">Blancos: {stats.votos_blancos.toLocaleString()}</span>
            <span className="bg-slate-50 px-2 py-1 rounded-md border border-slate-100">Nulos: {stats.votos_nulos.toLocaleString()}</span>
            <span className="bg-slate-900 text-white px-3 py-1 rounded-md shadow-sm">Total válidos: {(stats.votos_jach + stats.votos_patria).toLocaleString()}</span>
          </div>
        </div>
      </div>

      {/* Charts Grid - Responsive */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Timeline Chart */}
        <div className="card lg:col-span-2">
          <div className="flex justify-between items-center mb-6">
            <h3 className="text-sm font-black text-slate-800 uppercase tracking-widest flex items-center gap-2">
              <TrendingUp size={16} className="text-red-700" />
              Evolución del Conteo
            </h3>
            <span className="badge badge-yellow text-[10px] px-3">EN VIVO</span>
          </div>
          <div className="h-[280px] w-full">
            <ResponsiveContainer width="99.9%" height="100%">
              <AreaChart data={mockTimeline}>
                <defs>
                  <linearGradient id="colorJach" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#f5c518" stopOpacity={0.3}/>
                    <stop offset="95%" stopColor="#f5c518" stopOpacity={0}/>
                  </linearGradient>
                  <linearGradient id="colorPatria" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#dc2626" stopOpacity={0.3}/>
                    <stop offset="95%" stopColor="#dc2626" stopOpacity={0}/>
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#e2e8f0" vertical={false} />
                <XAxis dataKey="hora" stroke="#64748b" tick={{ fontSize: 10, fontWeight: 600 }} axisLine={false} tickLine={false} dy={10} />
                <YAxis stroke="#64748b" tick={{ fontSize: 10, fontWeight: 600 }} axisLine={false} tickLine={false} />
                <Tooltip
                  contentStyle={{ background: '#ffffff', border: '1px solid #e2e8f0', borderRadius: 12, boxShadow: '0 10px 15px -3px rgba(0,0,0,0.1)' }}
                  labelStyle={{ color: '#0f172a', fontWeight: 800, marginBottom: 4 }}
                />
                <Area type="monotone" dataKey="jach" name="JACHAJAKISA" stroke="#f5c518" fill="url(#colorJach)" strokeWidth={3} />
                <Area type="monotone" dataKey="patria" name="PATRIA-ORURO" stroke="#dc2626" fill="url(#colorPatria)" strokeWidth={3} />
              </AreaChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Pie Chart */}
        <div className="card">
          <h3 className="text-sm font-black text-slate-800 uppercase tracking-widest mb-6 flex items-center gap-2">
            <Zap size={16} className="text-yellow-500" />
            Distribución
          </h3>
          <div className="h-[280px] w-full">
            <ResponsiveContainer width="99.9%" height="100%">
              <PieChart>
                <Pie
                  data={pieData}
                  cx="50%"
                  cy="50%"
                  innerRadius={60}
                  outerRadius={90}
                  paddingAngle={5}
                  dataKey="value"
                >
                  {pieData.map((_, i) => (
                    <Cell key={i} fill={COLORS_PIE[i % COLORS_PIE.length]} />
                  ))}
                </Pie>
                <Legend
                  verticalAlign="bottom"
                  formatter={(val) => <span className="text-[10px] font-bold text-slate-500 uppercase tracking-tighter">{val}</span>}
                />
                <Tooltip contentStyle={{ borderRadius: 12, border: 'none', boxShadow: '0 10px 15px -3px rgba(0,0,0,0.1)' }} />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </div>
      </div>
    </div>
  )
}
