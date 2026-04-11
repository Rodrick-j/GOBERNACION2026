'use client'
import { useEffect, useState } from 'react'
import { supabase } from '@/lib/supabase'
import {
  Users, Vote, TrendingUp,
  CheckCircle, Clock, Trophy, Zap,
  RotateCcw, LayoutDashboard
} from 'lucide-react'
import dynamic from 'next/dynamic'
import { useQuery } from '@tanstack/react-query'

import {
  ResponsiveContainer, AreaChart, Area, XAxis, YAxis,
  CartesianGrid, Tooltip, PieChart, Pie, Cell, Legend
} from 'recharts'

const COLORS_PIE = ['#dc2626', '#f97316', '#94a3b8', '#6366f1']



export default function DashboardPage() {
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
  }, [])

  // 1. Query para Estadísticas Globales (Cacheado por 1 min)
  const { data: stats, isLoading, refetch } = useQuery({
    queryKey: ['global-stats'],
    queryFn: async () => {
      const [militantesRes, globalStatsRes, procesadasRes, topMuniStatsRes] = await Promise.all([
        supabase.from('militantes').select('id', { count: 'exact', head: true }),
        supabase.from('stats_global').select('*').maybeSingle(),
        supabase.from('resultados_mesa').select('id', { count: 'exact', head: true }),
        supabase.from('stats_municipios')
          .select('*, municipio:municipio_id(nombre, provincia:provincia_id(nombre))')
          .order('total_votos', { ascending: false })
          .limit(5)
      ])
      
      const g = globalStatsRes.data;
      const topMuni = (topMuniStatsRes.data || []).map((m: any) => ({
        municipio: m.municipio?.nombre,
        provincia: m.municipio?.provincia?.nombre,
        total_mesas: m.total_mesas,
        mesas_reportadas: m.mesas_reportadas,
        total_votos: m.total_votos
      }));

      return {
        total_militantes: militantesRes.count ?? 0,
        mesas_reportadas: g?.mesas_reportadas ?? 0,
        actas_procesadas: procesadasRes.count ?? 0,
        total_mesas: g?.total_mesas ?? 0,
        votos_jach: g?.votos_jachajakisa ?? 0,
        votos_patria: g?.votos_patria ?? 0,
        votos_blancos: g?.votos_blancos ?? 0,
        votos_nulos: g?.votos_nulos ?? 0,
        papeletas_no_utilizadas: g?.papeletas_no_utilizadas ?? 0,
        top_municipios: topMuni,
      }
    },
    staleTime: 1000 * 60, // 1 min de caché fresca
  })

  // Realtime updates con Debounce (Máximo 1 vez cada 5 segundos)
  useEffect(() => {
    let timeout: NodeJS.Timeout | null = null;
    const throttledRefetch = () => {
      if (timeout) return;
      refetch();
      timeout = setTimeout(() => { timeout = null }, 5000);
    };

    const channel = supabase
      .channel('dashboard_realtime')
      .on('postgres_changes', { event: '*', schema: 'public', table: 'stats_global' }, throttledRefetch)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'stats_municipios' }, throttledRefetch)
      .on('postgres_changes', { event: '*', schema: 'public', table: 'militantes' }, throttledRefetch)
      .subscribe()
    
    return () => { 
      if (timeout) clearTimeout(timeout);
      supabase.removeChannel(channel);
    }
  }, [refetch])

  if (!mounted) return <div style={{ height: '80vh', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--text-secondary)' }}>Cargando panel...</div>

  const s = stats || { total_militantes: 0, mesas_reportadas: 0, actas_procesadas: 0, total_mesas: 0, votos_jach: 0, votos_patria: 0, votos_blancos: 0, votos_nulos: 0, papeletas_no_utilizadas: 0, top_municipios: [] }
  
  const totalVotos = (s.votos_jach || 0) + (s.votos_patria || 0) + (s.votos_blancos || 0) + (s.votos_nulos || 0)
  const totalValidos = (s.votos_jach || 0) + (s.votos_patria || 0)
  const pctJach = totalValidos > 0 ? ((s.votos_jach / totalValidos) * 100).toFixed(1) : '0.0'
  const pctPatria = totalValidos > 0 ? ((s.votos_patria / totalValidos) * 100).toFixed(1) : '0.0'
  const pctMesas = (s.total_mesas || 0) > 0 ? ((s.mesas_reportadas / s.total_mesas) * 100).toFixed(1) : '0.0'
  const pctProcesadas = (s.total_mesas || 0) > 0 ? ((s.actas_procesadas / s.total_mesas) * 100).toFixed(1) : '0.0'

  const pieData = [
    { name: 'JACHAJAKISA', value: s.votos_jach || 1 },
    { name: 'PATRIA-ORURO', value: s.votos_patria || 1 },
    { name: 'Blancos', value: s.votos_blancos || 0 },
    { name: 'Nulos', value: s.votos_nulos || 0 },
  ].filter(d => d.value > 0)

  const kpis = [
    { label: 'Militantes Registrados', value: isLoading ? '...' : (s.total_militantes || 0).toLocaleString(), icon: Users, color: '#3b82f6', sub: 'Total en el padrón' },
    { label: 'Mesas Reportadas', value: isLoading ? '...' : `${s.mesas_reportadas || 0}/${s.total_mesas || 0}`, icon: Vote, color: '#2ecc71', sub: `${pctMesas}% de cobertura` },
    { label: 'Actas Procesadas', value: isLoading ? '...' : `${s.actas_procesadas || 0}/${s.total_mesas || 0}`, icon: CheckCircle, color: '#22c55e', sub: `${pctProcesadas}% recibidas` },
    { label: 'Papeletas Sobrantes', value: isLoading ? '...' : (s.papeletas_no_utilizadas || 0).toLocaleString(), icon: RotateCcw, color: '#6366f1', sub: 'No utilizadas' },
    { label: 'JACHAJAKISA', value: isLoading ? '...' : (s.votos_jach || 0).toLocaleString(), icon: Trophy, color: '#dc2626', sub: `${pctJach}% votos válidos` },
    { label: 'PATRIA-ORURO', value: isLoading ? '...' : (s.votos_patria || 0).toLocaleString(), icon: TrendingUp, color: '#f97316', sub: `${pctPatria}% votos válidos` },
  ]

  return (
    <div className="space-y-6 pb-20">
      {/* Header */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-6">
        <div>
          <div className="flex items-center gap-2 mb-2">
            <LayoutDashboard size={24} className="text-blue-600" />
            <h1 className="text-2xl md:text-3xl font-extrabold tracking-tight">
              Panel de Control — <span className="text-blue-600">Gobernación 2026</span>
            </h1>
          </div>
          <p className="text-slate-500 font-medium flex items-center gap-2">
            <Clock size={14} />
            Monitoreo en vivo · Instantáneo activado
          </p>
        </div>
        <button onClick={() => refetch()} className="btn btn-outline gap-2 px-4 py-2 border-slate-200">
          <RotateCcw size={16} /> Actualizar Datos
        </button>
      </div>

      {/* KPIs */}
      <div className="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-4">
        {kpis.map((k) => (
          <div key={k.label} className="kpi-card p-5">
            <div className="flex justify-between items-start mb-4">
              <div style={{ width: 32, height: 32, borderRadius: 8, background: `${k.color}18`, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <k.icon size={20} color={k.color} />
              </div>
              <span className="badge badge-green text-[10px]">LIVE</span>
            </div>
            <div className="text-2xl sm:text-2xl font-black mb-1 leading-tight" style={{ color: k.color }}>{k.value}</div>
            <div className="text-[10px] sm:text-xs font-bold text-slate-900 mb-0.5">{k.label}</div>
            <div className="text-[9px] sm:text-[10px] text-slate-500 font-medium">{k.sub}</div>
          </div>
        ))}
      </div>

      {/* Charts Area */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-6">
            <div className="card p-6">
                <div className="flex flex-col md:flex-row items-center justify-between gap-6">
                    <div className="text-center flex-1">
                        <div className="text-[10px] font-black text-slate-400 mb-1 tracking-widest uppercase">JACHAJAKISA</div>
                        <div className="text-5xl font-black text-red-600 leading-none mb-3">{pctJach}%</div>
                        <div className="badge bg-red-50 border-red-100 text-red-600">{(s.votos_jach || 0).toLocaleString()} votos</div>
                    </div>
                    <div className="w-14 h-14 rounded-full border-4 border-slate-100 flex items-center justify-center text-sm font-black text-slate-300">VS</div>
                    <div className="text-center flex-1">
                        <div className="text-[10px] font-black text-slate-400 mb-1 tracking-widest uppercase">PATRIA-ORURO</div>
                        <div className="text-5xl font-black text-orange-500 leading-none mb-3">{pctPatria}%</div>
                        <div className="badge border-orange-200 bg-orange-50 text-orange-600">{(s.votos_patria || 0).toLocaleString()} votos</div>
                    </div>
                </div>
                <div className="mt-8">
                    <div className="flex h-3 rounded-full overflow-hidden bg-slate-100 p-0.5 border border-slate-200">
                        <div className="rounded-l-full transition-all duration-1000" style={{ width: `${pctJach}%`, background: '#dc2626' }} />
                        <div className="flex-1 rounded-r-full bg-orange-500 transition-all duration-1000" />
                    </div>
                </div>
            </div>

            <div className="card p-8 bg-white border border-slate-100 shadow-xl shadow-slate-100">
                <div className="flex items-center justify-between mb-10">
                    <div>
                        <h3 className="text-[10px] font-black text-slate-400 uppercase tracking-[0.2em] mb-1">CONSOLIDADO DE RESULTADOS</h3>
                        <div className="text-2xl font-black text-slate-900">Resultados Generales</div>
                    </div>
                    <div className="text-right">
                        <div className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-1">TOTAL VOTOS</div>
                        <div className="text-2xl font-black text-blue-600">{(totalVotos || 0).toLocaleString()}</div>
                    </div>
                </div>

                <div className="space-y-8">
                    {[
                        { n: 'JACHAJAKISA', v: s.votos_jach, p: totalVotos > 0 ? (s.votos_jach / totalVotos * 100) : 0, c: '#dc2626', sub: 'Oruro Primero' },
                        { n: 'PATRIA-ORURO', v: s.votos_patria, p: totalVotos > 0 ? (s.votos_patria / totalVotos * 100) : 0, c: '#f97316', sub: 'Poder Ciudadano' },
                        { n: 'Blancos', v: s.votos_blancos, p: totalVotos > 0 ? (s.votos_blancos / totalVotos * 100) : 0, c: '#8899bb', sub: 'Neutrales' },
                        { n: 'Nulos', v: s.votos_nulos, p: totalVotos > 0 ? (s.votos_nulos / totalVotos * 100) : 0, c: '#6366f1', sub: 'Impugnados' },
                    ].map(m => (
                        <div key={m.n} className="group">
                            <div className="flex items-end justify-between mb-2">
                                <div>
                                    <span className="text-sm font-black text-slate-800 uppercase tracking-tighter">{m.n}</span>
                                    <span className="ml-2 text-[10px] font-bold text-slate-400 uppercase">{m.sub}</span>
                                </div>
                                <div className="text-right">
                                    <span className="text-lg font-black" style={{ color: m.c }}>{m.p.toFixed(1)}%</span>
                                    <span className="ml-2 text-xs font-bold text-slate-500">({(m.v || 0).toLocaleString()})</span>
                                </div>
                            </div>
                            <div className="h-4 bg-slate-50 rounded-full overflow-hidden p-1 border border-slate-100 shadow-inner">
                                <div 
                                    className="h-full rounded-full transition-all duration-1000 shadow-sm" 
                                    style={{ width: `${m.p}%`, background: m.c }} 
                                />
                            </div>
                        </div>
                    ))}
                </div>
            </div>
        </div>

        <div className="space-y-6 flex flex-col">
            <div className="card p-6 flex-1 flex flex-col">
                <div className="flex items-center justify-between mb-8">
                    <h3 className="text-[10px] font-black text-slate-400 uppercase tracking-[0.2em]">Distribución de Votos</h3>
                    <div className="flex gap-1">
                        <div className="w-1 h-1 rounded-full bg-slate-200" />
                        <div className="w-4 h-1 rounded-full bg-slate-200" />
                    </div>
                </div>
                
                <div className="flex-1 min-h-[350px] w-full relative group flex items-center justify-center">
                    {/* SVG Gradients Definition */}
                    <svg width="0" height="0" className="absolute">
                        <defs>
                            <linearGradient id="gradJacha" x1="0" y1="0" x2="0" y2="1">
                                <stop offset="0%" stopColor="#f87171" />
                                <stop offset="100%" stopColor="#dc2626" />
                            </linearGradient>
                            <linearGradient id="gradPatria" x1="0" y1="0" x2="0" y2="1">
                                <stop offset="0%" stopColor="#fb923c" />
                                <stop offset="100%" stopColor="#f97316" />
                            </linearGradient>
                            <linearGradient id="gradBlancos" x1="0" y1="0" x2="0" y2="1">
                                <stop offset="0%" stopColor="#cbd5e1" />
                                <stop offset="100%" stopColor="#94a3b8" />
                            </linearGradient>
                            <linearGradient id="gradNulos" x1="0" y1="0" x2="0" y2="1">
                                <stop offset="0%" stopColor="#818cf8" />
                                <stop offset="100%" stopColor="#6366f1" />
                            </linearGradient>
                            <filter id="shadow" x="-20%" y="-20%" width="140%" height="140%">
                                <feGaussianBlur in="SourceAlpha" stdDeviation="3" />
                                <feOffset dx="0" dy="4" result="offsetblur" />
                                <feComponentTransfer>
                                    <feFuncA type="linear" slope="0.2" />
                                </feComponentTransfer>
                                <feMerge>
                                    <feMergeNode />
                                    <feMergeNode in="SourceGraphic" />
                                </feMerge>
                            </filter>
                        </defs>
                    </svg>

                    {/* Indicador Central Premium */}
                    <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none z-10 py-12">
                        <div className="w-48 h-48 rounded-full bg-white/50 border border-slate-50 flex flex-col items-center justify-center shadow-[inset_0_2px_10px_rgba(0,0,0,0.02)]">
                            <span className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-1">TOTAL VOTOS</span>
                            <span className="text-4xl font-black text-slate-900 tracking-tighter">{(totalVotos || 0).toLocaleString()}</span>
                            <div className="w-8 h-1 bg-slate-100 rounded-full mt-2" />
                        </div>
                    </div>
                    
                    <ResponsiveContainer width="100%" height="100%">
                        <PieChart>
                            <Pie 
                              data={pieData} 
                              cx="50%" 
                              cy="50%" 
                              innerRadius={85} 
                              outerRadius={115} 
                              paddingAngle={8} 
                              cornerRadius={12}
                              dataKey="value"
                              stroke="none"
                              animationBegin={0}
                              animationDuration={1200}
                            >
                                {pieData.map((d, i) => (
                                    <Cell 
                                        key={i} 
                                        fill={
                                            d.name === 'JACHAJAKISA' ? 'url(#gradJacha)' :
                                            d.name === 'PATRIA-ORURO' ? 'url(#gradPatria)' :
                                            d.name === 'Blancos' ? 'url(#gradBlancos)' :
                                            'url(#gradNulos)'
                                        }
                                        style={{ filter: 'url(#shadow)' }}
                                        className="hover:opacity-90 transition-all duration-300 outline-none cursor-pointer"
                                    />
                                ))}
                            </Pie>
                            <Tooltip 
                                content={({ active, payload }) => {
                                    if (active && payload && payload.length) {
                                        const data = payload[0].payload;
                                        return (
                                            <div className="bg-white p-4 rounded-2xl shadow-2xl border border-slate-100 backdrop-blur-md bg-white/90">
                                                <p className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-1">{data.name}</p>
                                                <div className="flex items-end gap-2">
                                                    <p className="text-2xl font-black text-slate-900 leading-none">{(data.value || 0).toLocaleString()}</p>
                                                    <p className="text-sm font-bold text-slate-500 mb-0.5">VOTOS</p>
                                                </div>
                                            </div>
                                        );
                                    }
                                    return null;
                                }}
                            />
                        </PieChart>
                    </ResponsiveContainer>
                </div>

                {/* Leyenda Premium Personalizada */}
                <div className="grid grid-cols-2 gap-3 mt-8">
                    {pieData.map((d, i) => {
                        const colors = ['#dc2626', '#f97316', '#94a3b8', '#6366f1'];
                        const labels = {
                            'JACHAJAKISA': 'Jacha',
                            'PATRIA-ORURO': 'Patria',
                            'Blancos': 'Blancos',
                            'Nulos': 'Nulos'
                        };
                        return (
                            <div key={d.name} className="flex items-center gap-3 p-3 rounded-xl bg-slate-50/50 border border-transparent hover:border-slate-100 hover:bg-white transition-all">
                                <div className="w-3 h-3 rounded-full shadow-sm" style={{ background: colors[i % colors.length] }} />
                                <div className="flex flex-col">
                                    <span className="text-[10px] font-black text-slate-800 uppercase tracking-tight leading-none mb-1">{(labels as any)[d.name]}</span>
                                    <span className="text-xs font-bold text-slate-500 leading-none">
                                        {((d.value / (totalVotos || 1)) * 100).toFixed(1)}%
                                    </span>
                                </div>
                            </div>
                        );
                    })}
                </div>
            </div>
            
            <div className="card bg-slate-900 border-none text-white p-6 shadow-2xl shadow-blue-900/20">
                <h3 className="text-[10px] font-black text-slate-400 uppercase tracking-[0.2em] mb-5">Participación por Municipio</h3>
                <div className="space-y-4">
                    {s.top_municipios?.map((m: any) => {
                        const p = m.total_mesas > 0 ? (m.mesas_reportadas / m.total_mesas * 100) : 0;
                        return (
                            <div key={m.municipio} className="space-y-2">
                                <div className="flex justify-between items-center text-[10px] font-black uppercase">
                                    <span className="text-white">{m.municipio}</span>
                                    <span className="text-blue-400 text-[9px]">{m.mesas_reportadas}/{m.total_mesas} Mesas</span>
                                </div>
                                <div className="h-1 bg-white/5 rounded-full overflow-hidden">
                                    <div 
                                        className="h-full bg-blue-500 transition-all duration-1000 shadow-[0_0_8px_rgba(59,130,246,0.5)]" 
                                        style={{ width: `${p}%` }} 
                                    />
                                </div>
                            </div>
                        )
                    })}
                </div>
                <div className="mt-8 pt-6 border-t border-white/5">
                    <div className="text-[9px] font-black text-slate-500 uppercase tracking-[0.3em] mb-1">PROMEDIO DE COBERTURA</div>
                    <div className="text-3xl font-black text-white">{pctMesas}%</div>
                </div>
            </div>
        </div>
      </div>
    </div>
  )
}
