'use client'
import { useState, useEffect, useRef } from 'react'
import { appCache, supabase } from '@/lib/supabase'
import {
  LayoutDashboard, Users, Vote, Map, FileText,
  Settings, LogOut, Shield, ChevronRight,
  TrendingUp, AlertCircle, Activity, Lock, MapPin, ClipboardList
} from 'lucide-react'
import Link from 'next/link'
import { usePathname, useRouter } from 'next/navigation'

const navItems = [
  { label: 'Dashboard', href: '/dashboard', icon: LayoutDashboard, section: null },
  { label: 'Militantes', href: '/dashboard/militantes', icon: Users, section: 'REGISTRO' },
  { label: 'Control Electoral', href: '/dashboard/control', icon: Vote, section: 'ELECTORAL' },
  { label: 'Recintos (GPS)', href: '/dashboard/recintos', icon: MapPin, section: 'ELECTORAL' },
  { label: 'Delegados de Mesa', href: '/dashboard/delegados', icon: ClipboardList, section: 'ELECTORAL' },
  { label: 'Mapa en Vivo', href: '/dashboard/mapa', icon: Map, section: 'ELECTORAL' },
  { label: 'Reportes', href: '/dashboard/reportes', icon: FileText, section: 'ANÁLISIS' },
  { label: 'Auditoría', href: '/dashboard/auditoria', icon: Lock, section: 'ANÁLISIS' },
]

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  const pathname = usePathname()
  const router = useRouter()
  const [user, setUser] = useState<any>(null)
  const [profile, setProfile] = useState<any>(null)
  const [mounted, setMounted] = useState(false)
  const [isOnline, setIsOnline] = useState(true)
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
    // Si ya tenemos el usuario en caché, no bloqueamos nada
    if (appCache.user) {
      setUser(appCache.user)
      setMounted(true)
      return
    }

    if (isFetchingRef.current) return
    isFetchingRef.current = true
    setMounted(true)
    
    supabase.auth.getUser().then(async ({ data, error }: { data: { user: any }, error: any }) => {
      if (error || !data.user) {
        console.error('Auth error or user not found:', error)
        // Si hay error de refresco (o cualquier error de sesión), limpiamos y mandamos a login
        await supabase.auth.signOut()
        appCache.user = null
        appCache.userProfile = null
        router.push('/login')
      } else {
        setUser(data.user)
        appCache.user = data.user
        
        // Cargar el perfil real (nombre, rol)
        const { data: profileVal } = await supabase
          .from('usuarios')
          .select('nombre, apellido, roles(nombre)')
          .eq('id', data.user.id)
          .single()
        
        if (profileVal) {
          setProfile(profileVal)
          appCache.userProfile = profileVal
        }
      }
    }).catch(async (err: any) => {
      console.error('Fatal auth error:', err)
      await supabase.auth.signOut()
      router.push('/login')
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
    <div style={{ display: 'flex', width: '100%' }}>
      {/* Sidebar */}
      <aside className="sidebar">
        <div className="sidebar-logo">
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
        </div>

        <nav className="sidebar-nav">
          {navItems.map((item) => {
            const showSection = item.section && item.section !== lastSection
            if (item.section) lastSection = item.section
            const active = pathname === item.href
            return (
              <div key={item.href}>
                {showSection && (
                  <div className="nav-section">{item.section}</div>
                )}
                <Link href={item.href} className={`nav-item ${active ? 'active' : ''}`} prefetch={true}>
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
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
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
          <div style={{ display: 'flex', alignItems: 'center', gap: 16 }}>
            <span style={{ fontSize: 12, color: 'var(--text-secondary)' }}>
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
