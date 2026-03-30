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
    total_mesas: 0,
    votos_jach: 0,
    votos_patria: 0,
    votos_blancos: 0,
    votos_nulos: 0,
  })
  const [loading, setLoading] = useState(!CACHE_STATS)

  useEffect(() => {
    const fetchStats = async () => {
      const [militantesRes, resumenRes] = await Promise.all([
        supabase.from('militantes').select('id', { count: 'exact', head: true }),
        supabase.from('resumen_global').select('*').single(),
      ])
      const newStats = {
        total_militantes: militantesRes.count ?? 0,
        mesas_reportadas: resumenRes.data?.mesas_reportadas ?? 0,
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

  return (
    <div>
      {/* Header */}
      <div style={{ marginBottom: 28 }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 8 }}>
          <Zap size={20} color="var(--gold)" />
          <h1 style={{ fontSize: 22, fontWeight: 800 }}>
            Panel de Control — <span className="gradient-text">Elecciones 2026</span>
          </h1>
        </div>
        <p style={{ fontSize: 14, color: 'var(--text-secondary)' }}>
          Monitoreo en tiempo real · Oruro, Bolivia · Actualización automática cada 30 segundos
        </p>
      </div>

      {/* KPIs */}
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: 16, marginBottom: 24 }}>
        {kpis.map((k) => (
          <div key={k.label} className="kpi-card">
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 14 }}>
              <div style={{
                width: 40, height: 40, borderRadius: 10,
                background: `${k.color}18`,
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>
                <k.icon size={20} color={k.color} />
              </div>
              <span className="badge badge-green" style={{ fontSize: 10 }}>LIVE</span>
            </div>
            <div style={{ fontSize: 28, fontWeight: 800, color: k.color, marginBottom: 4 }}>
              {k.value}
            </div>
            <div style={{ fontSize: 13, fontWeight: 600, color: 'var(--text-primary)', marginBottom: 2 }}>
              {k.label}
            </div>
            <div style={{ fontSize: 12, color: 'var(--text-secondary)' }}>{k.sub}</div>
          </div>
        ))}
      </div>

      {/* VS Banner */}
      <div className="card" style={{ marginBottom: 24, padding: '20px 24px' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 16 }}>
          <div style={{ textAlign: 'center', flex: 1 }}>
            <div style={{ fontSize: 13, color: 'var(--text-secondary)', marginBottom: 4 }}>JACHAJAKISA</div>
            <div style={{ fontSize: 36, fontWeight: 900, color: '#f5c518' }}>{pctJach}%</div>
            <div style={{ fontSize: 14, color: 'var(--text-secondary)' }}>{stats.votos_jach.toLocaleString()} votos</div>
          </div>
          <div style={{ textAlign: 'center', padding: '0 16px' }}>
            <div style={{
              width: 48, height: 48, borderRadius: '50%',
              border: '2px solid var(--border)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              fontSize: 14, fontWeight: 700, color: 'var(--text-secondary)'
            }}>VS</div>
          </div>
          <div style={{ textAlign: 'center', flex: 1 }}>
            <div style={{ fontSize: 13, color: 'var(--text-secondary)', marginBottom: 4 }}>PATRIA-ORURO</div>
            <div style={{ fontSize: 36, fontWeight: 900, color: '#e63946' }}>{pctPatria}%</div>
            <div style={{ fontSize: 14, color: 'var(--text-secondary)' }}>{stats.votos_patria.toLocaleString()} votos</div>
          </div>
        </div>

        {/* Progress bar */}
        <div style={{ marginTop: 16 }}>
          <div style={{ display: 'flex', height: 10, borderRadius: 5, overflow: 'hidden' }}>
            <div style={{
              width: `${pctJach}%`,
              background: 'linear-gradient(90deg, #f5c518, #e6b800)',
              transition: 'width 1s ease'
            }} />
            <div style={{
              flex: 1,
              background: 'linear-gradient(90deg, #e63946, #c82333)',
            }} />
          </div>
          <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: 6, fontSize: 11, color: 'var(--text-secondary)' }}>
            <span>Blancos: {stats.votos_blancos.toLocaleString()}</span>
            <span>Nulos: {stats.votos_nulos.toLocaleString()}</span>
            <span>Total válidos: {(stats.votos_jach + stats.votos_patria).toLocaleString()}</span>
          </div>
        </div>
      </div>

      {/* Charts */}
      <div style={{ display: 'grid', gridTemplateColumns: '2fr 1fr', gap: 20 }}>
        {/* Timeline */}
        <div className="card">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
            <h3 style={{ fontSize: 15, fontWeight: 700 }}>Evolución del Conteo</h3>
            <span className="badge badge-yellow">Acumulado</span>
          </div>
          <ResponsiveContainer width="100%" height={240}>
            <AreaChart data={mockTimeline}>
              <defs>
                <linearGradient id="colorJach" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#f5c518" stopOpacity={0.3}/>
                  <stop offset="95%" stopColor="#f5c518" stopOpacity={0}/>
                </linearGradient>
                <linearGradient id="colorPatria" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#e63946" stopOpacity={0.3}/>
                  <stop offset="95%" stopColor="#e63946" stopOpacity={0}/>
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="#1e2d4a" />
              <XAxis dataKey="hora" stroke="#8899bb" tick={{ fontSize: 11 }} />
              <YAxis stroke="#8899bb" tick={{ fontSize: 11 }} />
              <Tooltip
                contentStyle={{ background: '#111827', border: '1px solid #1e2d4a', borderRadius: 8 }}
                labelStyle={{ color: '#f0f4ff' }}
              />
              <Area type="monotone" dataKey="jach" name="JACHAJAKISA" stroke="#f5c518" fill="url(#colorJach)" strokeWidth={2} />
              <Area type="monotone" dataKey="patria" name="PATRIA-ORURO" stroke="#e63946" fill="url(#colorPatria)" strokeWidth={2} />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Pie chart */}
        <div className="card">
          <h3 style={{ fontSize: 15, fontWeight: 700, marginBottom: 20 }}>Distribución de Votos</h3>
          <ResponsiveContainer width="100%" height={240}>
            <PieChart>
              <Pie
                data={pieData}
                cx="50%"
                cy="50%"
                innerRadius={60}
                outerRadius={90}
                paddingAngle={3}
                dataKey="value"
              >
                {pieData.map((_, i) => (
                  <Cell key={i} fill={COLORS_PIE[i % COLORS_PIE.length]} />
                ))}
              </Pie>
              <Legend
                formatter={(val) => <span style={{ fontSize: 12, color: 'var(--text-secondary)' }}>{val}</span>}
              />
              <Tooltip contentStyle={{ background: '#111827', border: '1px solid #1e2d4a', borderRadius: 8 }} />
            </PieChart>
          </ResponsiveContainer>
        </div>
      </div>
    </div>
  )
}
