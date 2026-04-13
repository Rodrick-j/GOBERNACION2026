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

  // 1. Query para Estadísticas Globales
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
    staleTime: 1000 * 60,
  })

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
    { name: 'JACHAJAKISA', value: s.votos_jach || 0 },
    { name: 'PATRIA-ORURO', value: s.votos_patria || 0 },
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
    <div className="space-y-4 pb-10 bg-[#f8fafc]">
      {/* NUCLEAR BANNER DE VERIFICACION */}
      <div className="bg-red-600 text-white p-2 text-center text-[10px] font-black uppercase tracking-[0.5em] animate-pulse rounded-lg shadow-xl shadow-red-900/20">
        ¡¡¡ MODO ESTRATÉGICO GUERRA 2026 ACTIVADO - ÚLTIMA VERSIÓN !!!
      </div>
      {/* Header */}
      <div className="flex flex-col xl:flex-row xl:items-end justify-between gap-6 relative">
        <div className="hidden 2xl:block absolute -top-6 -right-2 pointer-events-none select-none">
            <img src="/escudo_oruro_2026.png" alt="Escudo Oruro" className="h-24 w-auto drop-shadow-[0_20px_40px_rgba(0,0,0,0.2)]" />
        </div>

        <div className="flex items-center gap-4">
          <div>
            <div className="flex items-center gap-2 mb-2">
              <LayoutDashboard size={24} className="text-blue-600" />
              <h1 className="text-lg md:text-2xl font-black tracking-tight text-[#D4AF37] uppercase">
                ELECCIONES SUBNACIONALES — <span className="text-red-600">SEGUNDA VUELTA ORURO 2026</span>
              </h1>
            </div>
            <div className="flex items-center gap-4">
              <div className="flex items-center gap-2 px-3 py-1 bg-red-600 text-white rounded-full animate-pulse shadow-lg shadow-red-900/40">
                <Zap size={10} fill="currentColor" />
                <span className="text-[10px] font-black uppercase tracking-[0.2em]">Situación de Guerra</span>
              </div>
              <p className="text-slate-500 font-bold flex items-center gap-2 text-xs uppercase tracking-wider">
                <Clock size={14} className="text-blue-500" /> Monitoreo Estratégico Total
              </p>
              <button 
                onClick={() => refetch()} 
                className="flex items-center gap-1.5 px-3 py-1 text-[10px] font-bold uppercase tracking-wider border border-slate-200 bg-white rounded-lg hover:bg-slate-50 transition-all text-slate-600 shadow-sm active:scale-95"
              >
                <RotateCcw size={12} /> Actualizar Datos
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* SEGUNDA VUELTA - MONITOR */}
      <div className="relative overflow-hidden rounded-2xl bg-[#020617] p-2.5 text-white shadow-2xl border border-white/10 group max-w-[1100px] mx-auto">
        <div className="relative flex flex-col md:flex-row items-center gap-4 md:gap-8">


          <div className="flex-1 grid grid-cols-1 md:grid-cols-3 items-center gap-6">
            <div className="flex flex-col justify-center border-r border-white/5 pr-6">
              <span className="text-[8px] font-black text-slate-500 uppercase tracking-widest mb-1 italic">Ventaja Estratégica</span>
              <div className="flex items-center gap-2">
                <div className="flex items-center justify-center w-10 h-10 rounded-full bg-[#D4AF37]/10 border border-[#D4AF37]/30 shadow-[0_0_20px_rgba(212,175,55,0.1)]">
                   <Trophy size={20} className="text-[#D4AF37]" />
                </div>
                <div className="flex flex-col">
                   <span className="text-2xl font-black text-white tracking-tighter tabular-nums drop-shadow-[0_0_10px_rgba(255,255,255,0.2)]">
                     {(Math.abs((s.votos_jach || 0) - (s.votos_patria || 0))).toLocaleString()}
                   </span>
                   <span className="text-[8px] font-black text-[#D4AF37] uppercase tracking-widest">
                     {s.votos_jach > s.votos_patria ? 'Favorece JACHA' : 'Favorece PATRIA'}
                   </span>
                </div>
              </div>
            </div>

            <div className="flex items-center gap-3 group/item">
              <div className="text-right">
                <div className="text-[8px] font-black text-red-500 uppercase tracking-tighter mb-0.5">JACHAJAKISA</div>
                <div className="text-3xl font-black text-[#D4AF37] leading-none tracking-tighter">{pctJach}%</div>
                <div className="text-[10px] font-bold text-white mt-1 uppercase">{(s.votos_jach || 0).toLocaleString()} <span className="text-[8px] opacity-70">Votos</span></div>
              </div>
              <div className="flex-1 h-1 pr-4">
                <div className="h-full bg-white/10 rounded-full overflow-hidden">
                  <div className="h-full bg-red-600 shadow-[0_0_10px_rgba(220,38,38,0.5)] transition-all duration-1000" style={{ width: `${pctJach}%` }} />
                </div>
              </div>
            </div>

            <div className="flex items-center gap-3 group/item">
              <div className="text-right">
                <div className="text-[8px] font-black text-orange-500 uppercase tracking-tighter mb-0.5">PATRIA-ORURO</div>
                <div className="text-3xl font-black text-[#D4AF37] leading-none tracking-tighter">{pctPatria}%</div>
                <div className="text-[10px] font-bold text-white mt-1 uppercase">{(s.votos_patria || 0).toLocaleString()} <span className="text-[8px] opacity-70">Votos</span></div>
              </div>
              <div className="flex-1 h-1 pr-4">
                <div className="h-full bg-white/10 rounded-full overflow-hidden">
                  <div className="h-full bg-orange-500 shadow-[0_0_10px_rgba(249,115,22,0.5)] transition-all duration-1000" style={{ width: `${pctPatria}%` }} />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* KPIs */}
      <div className="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-4">
        {kpis.map((k) => (
          <div key={k.label} className="kpi-card p-3">
            <div className="flex justify-between items-start mb-2">
              <div style={{ width: 24, height: 24, borderRadius: 6, background: `${k.color}18`, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <k.icon size={14} color={k.color} />
              </div>
              <span className="badge badge-green text-[9px] py-0.5 px-2 font-black uppercase tracking-tighter">EN VIVO</span>
            </div>
            <div className="text-2xl font-black mb-1 leading-tight" style={{ color: k.color }}>{k.value}</div>
            <div className="text-[12px] font-bold text-slate-800 mb-1 leading-none uppercase tracking-tight">{k.label}</div>
            <div className="text-[12px] text-slate-500 font-bold leading-tight">{k.sub}</div>
          </div>
        ))}
      </div>

      {/* Charts Area - PREMIUM REDESIGN */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-6">
            {/* VS SECTION - HIGH IMPACT */}
            <div className="card relative overflow-hidden bg-white border-none shadow-[0_20px_60px_-15px_rgba(0,0,0,0.08)] group">
                <div className="absolute top-0 left-0 w-1/2 h-full bg-gradient-to-r from-red-600/[0.02] to-transparent pointer-events-none" />
                <div className="absolute top-0 right-0 w-1/2 h-full bg-gradient-to-l from-orange-500/[0.02] to-transparent pointer-events-none" />
                
                <div className="relative p-4 md:p-6 lg:px-10">
                    <div className="flex flex-col md:flex-row items-center justify-between gap-4 md:gap-8">
                        <div className={`text-center flex-1 transition-all duration-500 ${s.votos_jach > s.votos_patria ? 'scale-105 md:scale-110' : 'opacity-80'}`}>
                            <div className="text-[10px] font-black text-red-600 mb-2 tracking-[0.2em] uppercase">JACHAJAKISA</div>
                            <div className={`text-4xl md:text-6xl font-black leading-none mb-3 tracking-tighter ${s.votos_jach > s.votos_patria ? 'text-[#D4AF37] drop-shadow-[0_0_15px_rgba(212,175,55,0.4)]' : 'text-red-600'}`}>
                                {pctJach}%
                            </div>
                            <div className="flex flex-col items-center gap-1">
                                <span className={`text-[11px] font-black ${s.votos_jach > s.votos_patria ? 'text-red-800' : 'text-red-600'}`}>{(s.votos_jach || 0).toLocaleString()} VOTOS</span>
                                {s.votos_jach > s.votos_patria && (
                                    <span className="text-[9px] bg-[#D4AF37] text-white px-2 py-0.5 rounded-full font-black animate-pulse uppercase tracking-widest">Liderando</span>
                                )}
                            </div>
                        </div>

                        <div className="relative">
                            <div className="w-14 h-14 rounded-full bg-white border-4 border-slate-50 flex items-center justify-center text-[12px] font-black text-slate-400 shadow-xl z-20 relative">VS</div>
                            <div className="absolute -inset-2 rounded-full bg-gradient-to-b from-slate-100 to-transparent blur-md -z-10" />
                        </div>

                        <div className={`text-center flex-1 transition-all duration-500 ${s.votos_patria > s.votos_jach ? 'scale-105 md:scale-110' : 'opacity-80'}`}>
                            <div className="text-[10px] font-black text-orange-500 mb-2 tracking-[0.2em] uppercase">PATRIA-ORURO</div>
                            <div className={`text-4xl md:text-6xl font-black leading-none mb-3 tracking-tighter ${s.votos_patria > s.votos_jach ? 'text-[#D4AF37] drop-shadow-[0_0_15px_rgba(212,175,55,0.4)]' : 'text-orange-500'}`}>
                                {pctPatria}%
                            </div>
                            <div className="flex flex-col items-center gap-1">
                                <span className={`text-[11px] font-black ${s.votos_patria > s.votos_jach ? 'text-orange-700' : 'text-orange-500'}`}>{(s.votos_patria || 0).toLocaleString()} VOTOS</span>
                                {s.votos_patria > s.votos_jach && (
                                    <span className="text-[9px] bg-[#D4AF37] text-white px-2 py-0.5 rounded-full font-black animate-pulse uppercase tracking-widest">Liderando</span>
                                )}
                            </div>
                        </div>
                    </div>

                    <div className="mt-8 flex justify-center">
                        <div className="bg-slate-900 text-white px-3 md:px-4 py-1.5 rounded-full flex items-center gap-2 md:gap-3 border border-white/10 shadow-2xl scale-90 md:scale-100">
                             <span className="text-[9px] md:text-[10px] font-black text-slate-400 uppercase tracking-widest italic">Dif. Actual</span>
                             <div className="w-px h-4 bg-white/20" />
                             <span className="text-sm md:text-lg font-black text-[#D4AF37]">{(Math.abs((s.votos_jach || 0) - (s.votos_patria || 0))).toLocaleString()}</span>
                        </div>
                    </div>

                    <div className="mt-6 relative px-2">
                        <div className="flex h-3 rounded-full overflow-hidden bg-slate-100 border-4 border-white shadow-inner">
                            <div className="transition-all duration-1000 bg-red-600" style={{ width: `${pctJach}%` }} />
                            <div className="flex-1 bg-orange-500" />
                        </div>
                        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-1.5 h-6 bg-white shadow-md z-30 rounded-full border border-slate-200" style={{ left: `${pctJach}%` }} />
                    </div>
                </div>
            </div>

            {/* General Results Listing */}
            <div className="card p-4 md:p-8 bg-white border border-slate-100 shadow-xl shadow-slate-100">
                <div className="flex items-center justify-between mb-6 md:mb-10">
                    <div>
                        <h3 className="text-[10px] font-black text-slate-400 uppercase tracking-[0.2em] mb-1">AUDITORÍA DE VOTOS</h3>
                        <div className="text-2xl font-black text-slate-900">Resultados Consolidados</div>
                    </div>
                    <div className="text-right">
                        <div className="text-[10px] font-black text-slate-400 uppercase tracking-widest mb-1">TOTAL ACTAS</div>
                        <div className="text-2xl font-black text-blue-600">{(totalVotos || 0).toLocaleString()}</div>
                    </div>
                </div>

                <div className="space-y-6">
                    {[
                        { n: 'JACHAJAKISA', v: s.votos_jach, p: totalVotos > 0 ? (s.votos_jach / totalVotos * 100) : 0, c: '#dc2626', g: 'from-red-500 to-red-700', sub: 'Oruro Primero' },
                        { n: 'PATRIA-ORURO', v: s.votos_patria, p: totalVotos > 0 ? (s.votos_patria / totalVotos * 100) : 0, c: '#f97316', g: 'from-orange-400 to-orange-600', sub: 'Poder Ciudadano' },
                        { n: 'Blancos', v: s.votos_blancos, p: totalVotos > 0 ? (s.votos_blancos / totalVotos * 100) : 0, c: '#94a3b8', g: 'from-slate-400 to-slate-500', sub: 'Neutrales' },
                        { n: 'Nulos', v: s.votos_nulos, p: totalVotos > 0 ? (s.votos_nulos / totalVotos * 100) : 0, c: '#6366f1', g: 'from-indigo-400 to-indigo-600', sub: 'Impugnados' },
                    ].sort((a, b) => b.v - a.v).map((m, idx) => (
                        <div key={m.n} className="group relative">
                            <div className="flex items-center justify-between mb-2">
                                <div className="flex items-center gap-3">
                                    <div className={`w-8 h-8 rounded-lg flex items-center justify-center font-black shadow-lg ${idx === 0 ? 'bg-[#D4AF37] text-white animate-pulse' : 'bg-slate-200 text-slate-600'}`}>
                                        {idx === 0 ? <Trophy size={14} /> : idx + 1}
                                    </div>
                                    <div className="flex flex-col">
                                        <span className="text-sm font-black text-slate-800 uppercase tracking-tighter leading-none">{m.n}</span>
                                        <span className="text-[9px] font-bold text-slate-400 uppercase tracking-widest mt-1">{m.sub}</span>
                                    </div>
                                </div>
                                <div className="text-right flex-shrink-0">
                                    <div className="flex flex-baseline justify-end gap-1.5">
                                        <span className="text-xl md:text-3xl font-black tabular-nums tracking-tighter drop-shadow-sm" style={{ color: m.c }}>{m.p.toFixed(1)}%</span>
                                        {idx === 0 && (
                                            <div className="flex flex-col items-center">
                                                <span className="text-[9px] font-black text-[#D4AF37] uppercase tracking-widest leading-none">Ganador</span>
                                                <div className="w-1.5 h-1.5 rounded-full bg-[#D4AF37] animate-ping" />
                                            </div>
                                        )}
                                    </div>
                                    <div className="text-[12px] font-black text-slate-500 uppercase tracking-tighter">{(m.v || 0).toLocaleString()} VOTOS</div>
                                </div>
                            </div>
                            <div className="relative h-2.5 bg-slate-50 rounded-full overflow-hidden border border-slate-100 shadow-[inset_0_1px_4px_rgba(0,0,0,0.05)]">
                                <div 
                                    className={`h-full rounded-full transition-all duration-1000 shadow-[0_0_10px_rgba(0,0,0,0.1)] bg-gradient-to-r ${m.g}`} 
                                    style={{ 
                                        width: `${m.p}%`,
                                        boxShadow: `0 0 15px ${m.c}33`
                                    }} 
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
                    <h3 className="text-[10px] font-black text-slate-400 uppercase tracking-[0.2em]">Distribución Global</h3>
                    <div className="flex gap-1">
                        <div className="w-1 h-1 rounded-full bg-slate-200" />
                        <div className="w-4 h-1 rounded-full bg-slate-200" />
                    </div>
                </div>
                
                <div className="flex-1 min-h-[300px] md:min-h-[450px] w-full relative group flex items-center justify-center">
                    {/* SVG Filters & Executive Gradients */}
                    <svg width="0" height="0" className="absolute">
                        <defs>
                            <linearGradient id="gJachaExec" x1="0" y1="0" x2="1" y2="1">
                                <stop offset="0%" stopColor="#ff4d4d" />
                                <stop offset="50%" stopColor="#dc2626" />
                                <stop offset="100%" stopColor="#7f1d1d" />
                            </linearGradient>
                            <linearGradient id="gPatriaExec" x1="0" y1="0" x2="1" y2="1">
                                <stop offset="0%" stopColor="#fbbf24" />
                                <stop offset="50%" stopColor="#f59e0b" />
                                <stop offset="100%" stopColor="#92400e" />
                            </linearGradient>
                            <filter id="glow" x="-20%" y="-20%" width="140%" height="140%">
                                <feGaussianBlur stdDeviation="3" result="blur" />
                                <feComposite in="SourceGraphic" in2="blur" operator="over" />
                            </filter>
                        </defs>
                    </svg>

                    <div className="absolute inset-0 flex flex-col items-center justify-center pointer-events-none z-10">
                        <div className="w-28 h-28 rounded-full border border-slate-100 shadow-[inset_0_2px_10px_rgba(0,0,0,0.03)] flex flex-col items-center justify-center bg-white/40 backdrop-blur-md">
                            <span className="text-[7px] font-black text-slate-400 uppercase tracking-widest mb-0.5">Votos Totales</span>
                            <span className="text-xl font-black text-slate-900 leading-none">{(totalVotos || 0).toLocaleString()}</span>
                        </div>
                    </div>
                    
                    <ResponsiveContainer width="100%" height="100%">
                        <PieChart>
                            {/* Precision Outer Scale Ring */}
                            <Pie
                              data={Array.from({ length: 60 }).map((_, i) => ({ value: 1 }))}
                              cx="50%" cy="50%"
                              innerRadius={118} outerRadius={121}
                              dataKey="value"
                              stroke="none"
                              fill="#e2e8f0"
                              isAnimationActive={false}
                              opacity={0.3}
                            />
                            
                            <Pie 
                              data={pieData} 
                              cx="50%" cy="50%" 
                              innerRadius={75} outerRadius={105} 
                              paddingAngle={6} cornerRadius={12}
                              dataKey="value" stroke="none"
                              animationDuration={1500}
                              labelLine={true}
                              label={({ cx, cy, midAngle, innerRadius, outerRadius, value, name }) => {
                                const RADIAN = Math.PI / 180;
                                const radius = outerRadius + 25;
                                const x = cx + radius * Math.cos(-midAngle * RADIAN);
                                const y = cy + radius * Math.sin(-midAngle * RADIAN);
                                const pct = ((value / (totalVotos || 1)) * 100).toFixed(1);
                                
                                return (
                                  <g>
                                    <text 
                                      x={x} y={y} 
                                      fill="#1e293b" 
                                      textAnchor={x > cx ? 'start' : 'end'} 
                                      dominantBaseline="central"
                                      className="text-[10px] font-black uppercase tracking-tighter"
                                    >
                                      {name.split('-')[0]} <tspan fill={name === 'JACHAJAKISA' ? '#dc2626' : name === 'PATRIA-ORURO' ? '#f59e0b' : '#64748b'} className="font-black">{pct}%</tspan>
                                    </text>
                                    <path d={`M${cx + outerRadius * Math.cos(-midAngle * RADIAN)},${cy + outerRadius * Math.sin(-midAngle * RADIAN)}L${cx + (outerRadius+15) * Math.cos(-midAngle * RADIAN)},${cy + (outerRadius+15) * Math.sin(-midAngle * RADIAN)}L${x},${y}`} stroke="#e2e8f0" fill="none" />
                                  </g>
                                );
                              }}
                            >
                                {pieData.map((d, i) => (
                                    <Cell 
                                        key={i} 
                                        fill={
                                            d.name === 'JACHAJAKISA' ? 'url(#gJachaExec)' : 
                                            d.name === 'PATRIA-ORURO' ? 'url(#gPatriaExec)' : 
                                            COLORS_PIE[i % COLORS_PIE.length]
                                        }
                                        style={{ filter: 'url(#glow)' }}
                                    />
                                ))}
                            </Pie>
                        </PieChart>
                    </ResponsiveContainer>
                </div>

                <div className="grid grid-cols-4 gap-2 mt-4 px-2">
                    {pieData.map((d, i) => (
                        <div key={d.name} className="flex flex-col items-center p-2 rounded-xl bg-slate-50/50 border border-slate-100">
                            <span className="text-[7px] font-black text-slate-400 uppercase mb-1">{d.name.split('-')[0]}</span>
                            <span className="text-xs font-black text-slate-900 leading-none">{(d.value || 0).toLocaleString()}</span>
                        </div>
                    ))}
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
                                    <span className="text-blue-400">{m.mesas_reportadas}/{m.total_mesas}</span>
                                </div>
                                <div className="h-1 bg-white/5 rounded-full overflow-hidden">
                                    <div className="h-full bg-blue-500 transition-all duration-1000" style={{ width: `${p}%` }} />
                                </div>
                            </div>
                        )
                    })}
                </div>
            </div>
        </div>
      </div>
    </div>
  )
}
