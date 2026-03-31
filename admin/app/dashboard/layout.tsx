'use client'
import { useState, useEffect, useRef } from 'react'
import { appCache, supabase } from '@/lib/supabase'
import {
  LayoutDashboard, Users, Vote, Map, FileText,
  Settings, LogOut, Shield, ChevronRight,
  TrendingUp, AlertCircle, Activity, Lock, MapPin, ClipboardList,
  Menu, X
} from 'lucide-react'
import Link from 'next/link'
import { usePathname, useRouter } from 'next/navigation'

const navItems = [
  { label: 'Dashboard', href: '/dashboard', icon: LayoutDashboard, section: null, key: 'dashboard' },
  { label: 'Militantes', href: '/dashboard/militantes', icon: Users, section: 'REGISTRO', key: 'militantes' },
  { label: 'Control Electoral', href: '/dashboard/control', icon: Vote, section: 'ELECTORAL', key: 'control' },
  { label: 'Recintos (GPS)', href: '/dashboard/recintos', icon: MapPin, section: 'ELECTORAL', key: 'recintos' },
  { label: 'Delegados de Mesa', href: '/dashboard/delegados', icon: ClipboardList, section: 'ELECTORAL', key: 'delegados' },
  { label: 'Mapa en Vivo', href: '/dashboard/mapa', icon: Map, section: 'ELECTORAL', key: 'mapa' },
  { label: 'Reportes', href: '/dashboard/reportes', icon: FileText, section: 'ANÁLISIS', key: 'reportes' },
  { label: 'Auditoría', href: '/dashboard/auditoria', icon: Lock, section: 'ANÁLISIS', key: 'auditoria' },
]

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const pathname = usePathname()
  const router = useRouter()
  const [user, setUser] = useState<any>(null)
  const [profile, setProfile] = useState<any>(null)
  const [mounted, setMounted] = useState(false)
  const [isOnline, setIsOnline] = useState(true)
  const [showSidebar, setShowSidebar] = useState(false)
  const isFetchingRef = useRef(false)

  useEffect(() => {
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

  useEffect(() => {
    if (isFetchingRef.current) return
    isFetchingRef.current = true
    setMounted(true)

    // Carga inmediata si existe en cache
    if (appCache.user) setUser(appCache.user)
    if (appCache.userProfile) setProfile(appCache.userProfile)
    
    supabase.auth.getUser().then(async ({ data, error }: { data: { user: any }, error: any }) => {
      if (error || !data.user) {
        if (!appCache.user) {
          router.push('/login')
        }
      } else {
        setUser(data.user)
        appCache.user = data.user
        
        // Refrescar perfil en segundo plano
        const { data: profileVal } = await supabase
          .from('usuarios')
          .select('nombre, apellido, permisos, roles(nombre)')
          .eq('id', data.user.id)
          .single()
        
        if (profileVal) {
          setProfile(profileVal)
          appCache.userProfile = profileVal
        }
      }
    }).finally(() => {
      isFetchingRef.current = false
    })
  }, [router])

  const handleLogout = async () => {
    await supabase.auth.signOut()
    router.push('/login')
  }

  let lastSection = ''

  return (
    <div style={{ display: 'flex', width: '100%', position: 'relative' }}>
      {/* Sidebar Overlay (Mobile) */}
      {showSidebar && (
        <div 
          onClick={() => setShowSidebar(false)}
          className="modal-overlay" 
          style={{ zIndex: 45, opacity: 0.5 }} 
        />
      )}

      {/* Sidebar */}
      <aside className={`sidebar ${showSidebar ? 'sidebar-open' : ''}`}>
        <div className="sidebar-logo" style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{
              width: 40, height: 40,
              background: 'linear-gradient(135deg, #f5c518, #e6a800)',
              borderRadius: 10,
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              <Shield size={22} color="#0a0f1e" strokeWidth={2.5} />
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

        <nav className="sidebar-nav">
          {navItems.filter(item => {
            // El Superadmin siempre ve todo
            if (profile?.roles?.nombre === 'superadmin') return true
            // Si no hay perfil aún, no mostramos nada
            if (!profile) return false
            // Filtramos por la clave de permisos
            return profile.permisos?.[item.key] !== false
          }).map((item, idx, filteredArr) => {
            const showSection = item.section && (idx === 0 || filteredArr[idx-1].section !== item.section)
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
                  onClick={() => setShowSidebar(false)}
                >
                  <item.icon size={18} />
                  <span>{item.label}</span>
                  {active && <ChevronRight size={14} style={{ marginLeft: 'auto' }} />}
                </Link>
              </div>
            )
          })}
        </nav>

        {/* User info */}
        <div style={{ padding: '16px', borderTop: '1px solid var(--border)' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 12 }}>
            <div className="avatar">
              {user?.email?.[0]?.toUpperCase() ?? 'U'}
            </div>
            <div style={{ flex: 1, overflow: 'hidden' }}>
              <div style={{ fontSize: 13, fontWeight: 600, color: '#f0f4ff' }}>
                {profile ? `${profile.nombre} ${profile.apellido}` : user?.email?.split('@')[0]}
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
              <span style={{ marginLeft: 16, fontSize: 13, fontWeight: 600, color: 'var(--gold)' }}>
                Bienvenido, {profile.nombre}
              </span>
            )}
          </div>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
            <span style={{ fontSize: 12, color: 'var(--text-secondary)' }} className="hidden lg:block">
              {mounted ? new Date().toLocaleDateString('es-BO', { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' }) : ''}
            </span>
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
              Sin conexión a Internet. Los cambios se guardarán cuando vuelva la señal.
            </div>
          )}
          {children}
        </div>
      </main>
    </div>
  )
}
