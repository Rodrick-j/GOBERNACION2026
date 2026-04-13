'use client'
import { useState, useEffect, useMemo, memo } from 'react'
import { supabase } from '@/lib/supabase'
import {
  LayoutDashboard, Users, Vote, Map, FileText,
  ChevronRight, Activity, LogOut,
  Menu, X, Filter, Search, ShieldCheck, MapPin, ClipboardList, Lock, AlertCircle
} from 'lucide-react'
import Link from 'next/link'
import { usePathname, useRouter } from 'next/navigation'
import { useQuery, useQueryClient } from '@tanstack/react-query'

const navItems = [
  { label: 'Dashboard', href: '/dashboard', icon: LayoutDashboard, section: null, key: 'dashboard' },
  { label: 'Consulta Territorial', href: '/dashboard/filtros', icon: Search, section: 'ANÁLISIS', key: 'filtros' },
  { label: 'JEFES DE RECINTO Y DELEGADOS', href: '/dashboard/militantes', icon: Users, section: 'REGISTRO', key: 'militantes' },
  { label: 'Control Electoral', href: '/dashboard/control', icon: Vote, section: 'ELECTORAL', key: 'control' },
  { label: 'Recintos (GPS)', href: '/dashboard/recintos', icon: MapPin, section: 'ELECTORAL', key: 'recintos' },
  { label: 'Delegados de Mesa', href: '/dashboard/delegados', icon: ClipboardList, section: 'ELECTORAL', key: 'delegados' },
  { label: 'Mapa en Vivo', href: '/dashboard/mapa', icon: Map, section: 'ELECTORAL', key: 'mapa' },
  { label: 'Reportes', href: '/dashboard/reportes', icon: FileText, section: 'ANÁLISIS', key: 'reportes' },
  { label: 'Auditoría', href: '/dashboard/auditoria', icon: Lock, section: 'ANÁLISIS', key: 'auditoria' },
  { label: 'Administradores', href: '/dashboard/usuarios', icon: ShieldCheck, section: 'SISTEMA', key: 'usuarios' },
]

// Componente de Navegación Memoizado para evitar Re-renders pesados
const SidebarNav = memo(({ items, pathname, onClose }: { items: any[], pathname: string, onClose: () => void }) => {
  return (
    <nav className="sidebar-nav">
      {items.map((item, idx, filteredArr) => {
        const showSection = item.section && (idx === 0 || filteredArr[idx - 1].section !== item.section)
        const active = pathname === item.href
        return (
          <div key={item.href}>
            {showSection && (
              <div className="nav-section">{item.section}</div>
            )}
            <Link
              href={item.href}
              className={`nav-item ${active ? 'active' : ''}`}
              prefetch={true}
              onClick={onClose}
            >
              <item.icon size={18} />
              <span>{item.label}</span>
              {active && <ChevronRight size={14} style={{ marginLeft: 'auto' }} />}
            </Link>
          </div>
        )
      })}
    </nav>
  )
})
SidebarNav.displayName = 'SidebarNav'

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const pathname = usePathname()
  const router = useRouter()
  const queryClient = useQueryClient()
  const [mounted, setMounted] = useState(false)
  const [showSidebar, setShowSidebar] = useState(false)
  const [isOnline, setIsOnline] = useState(true)

  useEffect(() => {
    setMounted(true)
    setIsOnline(navigator.onLine)
    const handleOnline = () => setIsOnline(true)
    const handleOffline = () => setIsOnline(false)
    window.addEventListener('online', handleOnline)
    window.addEventListener('offline', handleOffline)
    return () => {
      window.removeEventListener('online', handleOnline)
      window.removeEventListener('offline', handleOffline)
    }
  }, [])

  // 1. Query para la sesión/usuario (Cacheado por 5 min)
  const { data: user, isLoading: userLoading } = useQuery({
    queryKey: ['auth-user'],
    queryFn: async () => {
      const { data: { user }, error } = await supabase.auth.getUser()
      if (error || !user) throw error || new Error('No user')
      return user
    },
    staleTime: 1000 * 60 * 5,
    retry: false
  })

  // 2. Query para el perfil del usuario (Cacheado por 5 min)
  const { data: profile, isLoading: profileLoading } = useQuery({
    queryKey: ['user-profile', user?.id],
    queryFn: async () => {
      if (!user?.id) return null
      const { data, error } = await supabase
        .from('usuarios')
        .select('nombre, apellido, permisos, roles(nombre)')
        .eq('id', user.id)
        .single()
      if (error) throw error
      return data
    },
    enabled: !!user?.id,
    staleTime: 1000 * 60 * 5
  })

  // Memoizar el filtrado de navegación para evitar procesarlo en cada clic
  const filteredNavItems = useMemo(() => {
    return navItems.filter(item => {
      if (profile?.roles?.nombre === 'superadmin') return true
      if (!profile) return item.key === 'dashboard'
      return profile.permisos?.[item.key] !== false
    })
  }, [profile])

  useEffect(() => {
    if (!userLoading && !user && mounted) {
      router.push('/login')
    }
  }, [user, userLoading, mounted, router])

  // Cerrar sidebar automáticamente al cambiar de ruta (Fix para móviles y Cloudflare)
  useEffect(() => {
    setShowSidebar(false)
  }, [pathname])

  const handleLogout = async () => {
    await supabase.auth.signOut()
    queryClient.clear()
    router.push('/login')
  }

  const isLoading = userLoading || (user && profileLoading)

  return (
    <div style={{ display: 'flex', width: '100%', position: 'relative' }}>
      {/* Sidebar Overlay (Mobile) */}
      <div 
        onClick={() => setShowSidebar(false)}
        className={`modal-overlay ${showSidebar ? 'opacity-50 pointer-events-auto' : 'opacity-0 pointer-events-none'}`} 
        style={{ 
          zIndex: 45, 
          transition: 'opacity 0.3s ease',
          display: 'block', // Siempre presente pero invisible/intocable si no está abierto
          background: 'rgba(0,0,0,0.7)'
        }} 
      />

      {/* Sidebar */}
      <aside className={`sidebar ${showSidebar ? 'sidebar-open' : ''}`} style={{ height: '100dvh' }}>
        <div className="sidebar-logo" style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{
              width: 40, height: 40,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
              backgroundColor: 'rgba(255,255,255,0.05)',
              borderRadius: '50%',
              overflow: 'hidden',
              flexShrink: 0
            }}>
              <img 
                src="/brand-logo.png" 
                alt="Logo Jach'a Oruro" 
                style={{ width: '85%', height: '85%', objectFit: 'contain' }} 
              />
            </div>
            <div>
              <div style={{ fontSize: 14, fontWeight: 800, color: '#f0f4ff' }}>JACHAJAKISA</div>
              <div style={{ fontSize: 11, color: '#8899bb' }}>Sistema Electoral 2026</div>
            </div>
          </div>
          <button 
            onClick={() => setShowSidebar(false)}
            className="md:hidden"
            style={{ background: 'transparent', border: 'none', color: '#8899bb', padding: 4 }}
          >
            <X size={24} />
          </button>
        </div>

        <SidebarNav 
            items={filteredNavItems} 
            pathname={pathname} 
            onClose={() => setShowSidebar(false)} 
        />

        <div style={{ padding: '16px', borderTop: '1px solid var(--border)' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 12 }}>
            <div className="avatar">
              {isLoading ? '...' : (user?.email?.[0]?.toUpperCase() ?? 'U')}
            </div>
            <div style={{ flex: 1, overflow: 'hidden' }}>
              <div style={{ fontSize: 13, fontWeight: 600, color: '#f0f4ff' }}>
                {profile ? `${profile.nombre} ${profile.apellido}` : (user?.email?.split('@')[0] || 'Cargando...')}
              </div>
              <div style={{ fontSize: 11, color: '#8899bb' }}>
                {(profile as any)?.roles?.nombre || 'Administrador'}
              </div>
            </div>
          </div>
          <button onClick={handleLogout} className="btn btn-outline" style={{ width: '100%', justifyContent: 'center', fontSize: 13 }}>
            <LogOut size={15} />
            Cerrar Sesión
          </button>
        </div>
      </aside>

      {/* Main */}
      <main className="main">
        {/* Topbar */}
        <div className="topbar">
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <button 
              onClick={() => setShowSidebar(!showSidebar)}
              className="md:hidden p-2 rounded-lg hover:bg-gray-100 transition-colors"
              title="Menu"
            >
              {showSidebar ? <X size={20} /> : <Menu size={20} />}
            </button>

            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }} className="hidden sm:flex">
              <Activity size={16} color="var(--green)" />
              <span style={{ fontSize: 13, color: 'var(--text-secondary)' }}>Sistema activo</span>
              <span className="pulse" style={{
                width: 8, height: 8, borderRadius: '50%',
                background: 'var(--green)', display: 'inline-block', marginLeft: 4
              }} />
              {profile && (
                <span style={{ marginLeft: 16, fontSize: 13, fontWeight: 600, color: 'var(--gold)' }} className="hidden lg:block">
                  Bienvenido, {profile.nombre}
                </span>
              )}
            </div>
          </div>

          <div className="hidden xl:flex items-center gap-2 flex-1 justify-center px-4">
            {[
              { label: 'Filtros', icon: Filter, href: '/dashboard/filtros', id: 'filtros', color: '#6366f1' },
              { label: 'JEFES DE RECINTO Y DELEGADOS', icon: Users, href: '/dashboard/militantes', id: 'militantes', color: '#2563eb' },
              { label: 'Control Electoral', icon: Vote, href: '/dashboard/control', id: 'control', color: '#1e293b' },
              { label: 'Mapa Geográfico', icon: MapPin, href: '/dashboard/mapa', id: 'mapa', color: '#0d9488' }
            ].filter(btn => {
              if (btn.id === 'filtros') return true;
              if (profile?.roles?.nombre === 'superadmin') return true;
              if (!profile) return false;
              return profile?.permisos?.[btn.id] !== false;
            }).map((btn) => (
              <Link
                key={btn.id}
                href={btn.href}
                className="flex items-center gap-2 px-3 py-1.5 rounded-xl border border-slate-200 bg-white hover:bg-slate-50 transition-all shadow-sm group whitespace-nowrap"
                title={btn.label}
              >
                <div style={{ background: `${btn.color}15`, padding: 5, borderRadius: 8 }}>
                    <btn.icon size={14} color={btn.color} />
                </div>
                <span style={{ fontSize: 11, fontWeight: 800, color: 'var(--text-primary)', textTransform: 'uppercase', letterSpacing: '-0.02em' }}>
                    {btn.label}
                </span>
              </Link>
            ))}
          </div>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <div className="badge badge-yellow">ORURO 2026</div>
          </div>
        </div>

        <div className="page-content fade-in">
          {!isOnline && (
            <div style={{
              background: 'var(--red)',
              color: 'white',
              padding: '8px 16px',
              borderRadius: '8px',
              marginBottom: '16px',
              display: 'flex',
              alignItems: 'center',
              gap: 10,
              fontSize: '13px',
              fontWeight: 600,
              boxShadow: '0 4px 12px rgba(220, 38, 38, 0.3)'
            }}>
              <AlertCircle size={16} />
              Sin conexión a Internet.
            </div>
          )}
          {children}
        </div>
      </main>
    </div>
  )
}
