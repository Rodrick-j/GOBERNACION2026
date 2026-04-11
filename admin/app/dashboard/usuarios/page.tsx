'use client'
import { useEffect, useState, useCallback } from 'react'
import { appCache, supabase, logAuditAction, safeMutation } from '@/lib/supabase'
import { 
  ShieldCheck, Search, Plus, UserPlus, Shield, 
  Settings, Trash2, Loader2, CheckCircle, X, Edit2,
  LayoutDashboard, Users, Vote, MapPin, ClipboardList, Map, FileText, Lock
} from 'lucide-react'

type Usuario = {
  id: string
  nombre: string
  apellido: string
  ci: string
  permisos: any
  roles: { nombre: string } | null
}

const SECTIONS = [
  { key: 'dashboard', label: 'Dashboard General', icon: LayoutDashboard },
  { key: 'filtros', label: 'Consulta Territorial', icon: Search },
  { key: 'militantes', label: 'Gestión de Militantes', icon: Users },
  { key: 'control', label: 'Control Electoral', icon: Vote },
  { key: 'recintos', label: 'Mapa de Recintos', icon: MapPin },
  { key: 'delegados', label: 'Delegados de Mesa', icon: ClipboardList },
  { key: 'mapa', label: 'Mapa en Vivo', icon: Map },
  { key: 'reportes', label: 'Reportes y PDF', icon: FileText },
  { key: 'auditoria', label: 'Logs de Auditoría', icon: Lock },
]

export default function UsuariosPage() {
  const [usuarios, setUsuarios] = useState<Usuario[]>([])
  const [loading, setLoading] = useState(true)
  const [searchQuery, setSearchQuery] = useState('')
  
  // Modal de búsqueda/habilitación de militantes
  const [showAssignModal, setShowAssignModal] = useState(false)
  const [assignStep, setAssignStep] = useState(1) // 1: Buscar, 2: Confirmar/Editar
  const [militanteSearch, setMilitanteSearch] = useState('')
  const [militantesResult, setMilitantesResult] = useState<any[]>([])
  const [searchingMilitante, setSearchingMilitante] = useState(false)
  const [selectedMilitante, setSelectedMilitante] = useState<any>(null)
  const [promotionData, setPromotionData] = useState({ nombre: '', apellido: '', ci: '', telefono: '' })

  // Modal de permisos
  const [showPermisosModal, setShowPermisosModal] = useState(false)
  const [selectedUser, setSelectedUser] = useState<Usuario | null>(null)
  const [userPermisos, setUserPermisos] = useState<any>({})
  const [savingPermisos, setSavingPermisos] = useState(false)

  // Modal de edición de perfil (para usuarios ya existentes)
  const [showEditProfileModal, setShowEditProfileModal] = useState(false)
  const [profileForm, setProfileForm] = useState({ nombre: '', apellido: '', ci: '', telefono: '' })

  const [successMsg, setSuccessMsg] = useState('')
  const [errorMsg, setErrorMsg] = useState('')

  const fetchUsuarios = useCallback(async () => {
    setLoading(true)
    const { data } = await supabase
      .from('usuarios')
      .select('id, nombre, apellido, ci, telefono, permisos, roles(nombre)')
      .order('nombre')
    
    if (data) setUsuarios(data as any[])
    setLoading(false)
  }, [])

  useEffect(() => {
    fetchUsuarios()
  }, [fetchUsuarios])

  const searchMilitantes = async (query: string) => {
    if (query.length < 3) return
    setSearchingMilitante(true)
    const { data } = await supabase
      .from('militantes')
      .select('id, nombre, apellido_paterno, apellido_materno, ci, telefono')
      .or(`nombre.ilike.%${query}%,apellido_paterno.ilike.%${query}%,ci.ilike.%${query}%`)
      .limit(5)
    
    setMilitantesResult(data || [])
    setSearchingMilitante(false)
  }

  const startPromotion = (m: any) => {
    setSelectedMilitante(m)
    setPromotionData({
      nombre: m.nombre || '',
      apellido: m.apellido_paterno || '',
      ci: m.ci || '',
      telefono: m.telefono || ''
    })
    setAssignStep(2)
  }

  const handleFinalPromote = async () => {
    if (!selectedMilitante) return
    setLoading(true)
    setErrorMsg('')

    // 1. Validar teléfono (requerido para login)
    if (!promotionData.telefono || promotionData.telefono.length < 8) {
      setErrorMsg('El número de teléfono es obligatorio (mínimo 8 dígitos) para habilitar el acceso.')
      setLoading(false)
      return
    }

    // 2. Actualizar militante por si hubo correcciones en nombre/teléfono
    const { error: updateError } = await supabase
      .from('militantes')
      .update({
        nombre: promotionData.nombre,
        apellido_paterno: promotionData.apellido,
        telefono: promotionData.telefono,
        ci: promotionData.ci
      })
      .eq('id', selectedMilitante.id)

    if (updateError) {
      setErrorMsg('Error al actualizar datos del militante: ' + updateError.message)
      setLoading(false)
      return
    }

    // 3. Habilitar acceso
    const { error } = await supabase.rpc('crear_usuario_desde_militante', { m_id: selectedMilitante.id })
    
    if (error) {
      setErrorMsg('Error al habilitar acceso: ' + error.message)
    } else {
      setSuccessMsg(`Acceso habilitado para ${promotionData.nombre}. Su usuario es ${promotionData.telefono}@jacha.bo`)
      setShowAssignModal(false)
      setAssignStep(1)
      fetchUsuarios()
      setTimeout(() => setSuccessMsg(''), 5000)
    }
    setLoading(false)
  }

  const openEditProfile = (u: Usuario) => {
    setSelectedUser(u)
    setProfileForm({
      nombre: u.nombre,
      apellido: u.apellido,
      ci: u.ci,
      telefono: (u as any).telefono || ''
    })
    setShowEditProfileModal(true)
  }

  const handleUpdateProfile = async () => {
    if (!selectedUser) return
    setLoading(true)
    setErrorMsg('')

    // 1. Actualizar perfil público
    const { error: profileError } = await supabase
      .from('usuarios')
      .update({
        nombre: profileForm.nombre,
        apellido: profileForm.apellido,
        ci: profileForm.ci,
        telefono: profileForm.telefono,
        email: `${profileForm.telefono}@jacha.bo` // Mantener email sincronizado
      })
      .eq('id', selectedUser.id)

    if (profileError) {
      setErrorMsg('Error al actualizar perfil: ' + profileError.message)
      setLoading(false)
      return
    }

    // 2. Sincronizar credenciales de acceso (auth.users)
    const { error: syncError } = await supabase.rpc('sincronizar_auth_usuario', { 
      u_id: selectedUser.id, 
      nuevo_telefono: profileForm.telefono 
    })

    if (syncError) {
      setErrorMsg('Perfil guardado, pero error al sincronizar login: ' + syncError.message)
    } else {
      setSuccessMsg(`Perfil y credenciales actualizados. Nuevo usuario: ${profileForm.telefono}`)
      setShowEditProfileModal(false)
      fetchUsuarios()
      setTimeout(() => setSuccessMsg(''), 5000)
    }
    setLoading(false)
  }

  const openPermisos = (u: Usuario) => {
    setSelectedUser(u)
    setUserPermisos(u.permisos || {
      dashboard: true, filtros: true, militantes: true, control: true,
      recintos: true, delegados: true, mapa: true, reportes: true, auditoria: true,
      usuarios: false
    })
    setShowPermisosModal(true)
  }

  const handleSavePermisos = async () => {
    if (!selectedUser) return
    setSavingPermisos(true)
    const { error } = await supabase
      .from('usuarios')
      .update({ permisos: userPermisos })
      .eq('id', selectedUser.id)

    if (error) {
      setErrorMsg('Error al actualizar permisos: ' + error.message)
    } else {
      setSuccessMsg('Permisos actualizados para ' + selectedUser.nombre)
      setShowPermisosModal(false)
      fetchUsuarios()
      setTimeout(() => setSuccessMsg(''), 3000)
    }
    setSavingPermisos(false)
  }

  // Filtrar militantes que ya son administradores para no duplicar
  const m_results_filtered = militantesResult.filter(m => 
    !usuarios.some(u => u.ci === m.ci)
  )

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, paddingBottom: 60 }}>
      
      {/* Header */}
      <div style={{ 
        display: 'flex', alignItems: 'center', justifyContent: 'space-between', 
        padding: '32px 40px', background: 'linear-gradient(135deg, #1e293b 0%, #0f172a 100%)',
        borderRadius: 40, color: 'white', boxShadow: '0 20px 40px -15px rgba(0,0,0,0.3)',
        position: 'relative', overflow: 'hidden'
      }}>
        <div style={{ position: 'relative', zIndex: 10 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 12, marginBottom: 8 }}>
            <div style={{ padding: 10, background: '#f5c518', borderRadius: 12, color: '#0f172a' }}>
              <ShieldCheck size={24} />
            </div>
            <h1 style={{ fontSize: 28, fontWeight: 900, letterSpacing: '-0.03em' }}>Gestión de Administradores</h1>
          </div>
          <p style={{ color: '#94a3b8', fontSize: 14 }}>Configura accesos y permisos granulares para el personal operativo.</p>
        </div>
        <button 
          onClick={() => setShowAssignModal(true)}
          className="btn btn-gold"
          style={{ padding: '14px 28px', borderRadius: 16, fontSize: 14 }}
        >
          <UserPlus size={18} /> Asignar Administrador
        </button>
      </div>

      {successMsg && (
        <div style={{ background: '#ecfdf5', border: '1px solid #10b981', color: '#047857', padding: '12px 20px', borderRadius: 16, fontSize: 14, fontWeight: 600 }}>
          {successMsg}
        </div>
      )}
      {errorMsg && (
        <div style={{ background: '#fef2f2', border: '1px solid #ef4444', color: '#b91c1c', padding: '12px 20px', borderRadius: 16, fontSize: 14, fontWeight: 600 }}>
          {errorMsg}
        </div>
      )}

      {/* Tabla de Usuarios */}
      <div className="card" style={{ borderRadius: 32, padding: 0, overflow: 'hidden' }}>
        <div style={{ padding: '24px 32px', borderBottom: '1px solid var(--border)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <h3 style={{ fontWeight: 800, color: 'var(--text-primary)' }}>Cuentas de Acceso</h3>
          <div style={{ position: 'relative' }}>
            <Search style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', color: '#94a3b8' }} size={16} />
            <input 
              type="text" className="input" placeholder="Buscar administrador..." 
              style={{ width: 300, paddingLeft: 40, height: 40, fontSize: 13 }}
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
            />
          </div>
        </div>
        
        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse' }}>
            <thead>
              <tr style={{ background: '#f8fafc' }}>
                <th style={{ padding: '16px 32px' }}>NOMBRE Y APELLIDO</th>
                <th>CÉDULA (CI)</th>
                <th>ROL ACTUAL</th>
                <th>PERMISOS</th>
                <th style={{ textAlign: 'right', paddingRight: 32 }}>ACCIONES</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                   <td colSpan={5} style={{ textAlign: 'center', padding: 60 }}>
                      <Loader2 className="animate-spin" size={32} style={{ margin: '0 auto', color: 'var(--gold)' }} />
                      <p style={{ marginTop: 12, fontWeight: 600, color: '#64748b' }}>Cargando personal...</p>
                   </td>
                </tr>
              ) : usuarios.filter(u => `${u.nombre} ${u.apellido} ${u.ci}`.toLowerCase().includes(searchQuery.toLowerCase())).map(u => (
                <tr key={u.id}>
                  <td style={{ padding: '16px 32px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
                      <div className="avatar">{u.nombre[0]}</div>
                      <div style={{ fontWeight: 800 }}>{u.nombre} {u.apellido}</div>
                    </div>
                  </td>
                  <td style={{ fontWeight: 600, color: '#64748b' }}>{u.ci}</td>
                  <td>
                    <span className={`badge ${u.roles?.nombre === 'superadmin' ? 'badge-yellow' : 'badge-blue'}`}>
                      {u.roles?.nombre?.toUpperCase() || 'ADMIN'}
                    </span>
                  </td>
                  <td>
                    <div style={{ display: 'flex', gap: 4 }}>
                      {Object.keys(u.permisos || {}).filter(k => u.permisos[k]).slice(0, 3).map(k => (
                        <div key={k} style={{ width: 8, height: 8, borderRadius: '50%', background: '#10b981' }} title={k} />
                      ))}
                      {(Object.keys(u.permisos || {}).filter(k => u.permisos[k]).length > 3) && (
                        <span style={{ fontSize: 10, color: '#94a3b8' }}>+</span>
                      )}
                    </div>
                  </td>
                  <td style={{ textAlign: 'right', paddingRight: 32 }}>
                    <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end' }}>
                      <button 
                        onClick={() => openEditProfile(u)}
                        className="btn btn-outline" 
                        style={{ padding: '8px 12px', borderRadius: 12, fontSize: 12, borderColor: '#e2e8f0' }}
                        title="Editar Perfil"
                      >
                        <Edit2 size={14} />
                      </button>
                      <button 
                        onClick={() => openPermisos(u)}
                        className="btn btn-outline" 
                        style={{ padding: '8px 16px', borderRadius: 12, fontSize: 12 }}
                      >
                        <Settings size={14} /> Permisos
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Modal - Asignar Nuevo (Buscador + Confirmación) */}
      {showAssignModal && (
        <div className="modal-overlay">
          <div className="modal" style={{ maxWidth: 500 }}>
            <div className="modal-header">
               <h2 style={{ fontWeight: 900 }}>{assignStep === 1 ? 'Habilitar Nuevo Administrador' : 'Confirmar Datos de Acceso'}</h2>
               <button onClick={() => { setShowAssignModal(false); setAssignStep(1); }}><X /></button>
            </div>
            
            {assignStep === 1 ? (
              <>
                <p style={{ fontSize: 13, color: '#64748b', marginBottom: 20 }}>Busca a un militante registrado para habilitarle credenciales de acceso al sistema.</p>
                <div style={{ position: 'relative', marginBottom: 20 }}>
                  <Search style={{ position: 'absolute', left: 12, top: 12, color: '#94a3b8' }} size={18} />
                  <input 
                    type="text" className="input" placeholder="Nombre o CI del militante..." 
                    style={{ paddingLeft: 42, height: 44 }}
                    value={militanteSearch}
                    onChange={(e) => {
                      setMilitanteSearch(e.target.value)
                      searchMilitantes(e.target.value)
                    }}
                  />
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  {searchingMilitante ? (
                    <div style={{ textAlign: 'center', padding: 20 }}>
                      <Loader2 className="animate-spin" size={24} style={{ margin: '0 auto' }} />
                    </div>
                  ) : m_results_filtered.map(m => (
                    <div key={m.id} style={{ 
                      display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                      padding: '12px 16px', background: '#f8fafc', borderRadius: 12, border: '1px solid #e2e8f0'
                    }}>
                      <div>
                        <div style={{ fontSize: 14, fontWeight: 800 }}>{m.nombre} {m.apellido_paterno}</div>
                        <div style={{ fontSize: 11, color: '#94a3b8' }}>CI: {m.ci} — Tel: {m.telefono || 'Sin tel'}</div>
                      </div>
                      <button 
                        onClick={() => startPromotion(m)}
                        className="btn btn-gold" 
                        style={{ padding: '6px 12px', fontSize: 11, borderRadius: 8 }}
                      >
                        Seleccionar
                      </button>
                    </div>
                  ))}
                </div>
              </>
            ) : (
              <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
                <p style={{ fontSize: 13, color: '#64748b' }}>Verifica y corrige los datos si es necesario. El número de teléfono será su **usuario de acceso**.</p>
                
                <div className="form-group">
                  <label className="label">Nombre(s)</label>
                  <input className="input" value={promotionData.nombre} onChange={e => setPromotionData({...promotionData, nombre: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="label">Apellido(s)</label>
                  <input className="input" value={promotionData.apellido} onChange={e => setPromotionData({...promotionData, apellido: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="label">Cédula de Identidad (CI)</label>
                  <input className="input" value={promotionData.ci} onChange={e => setPromotionData({...promotionData, ci: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="label" style={{ color: 'var(--gold)', fontWeight: 800 }}>Número de Celular (Login) *</label>
                  <input className="input" type="tel" value={promotionData.telefono} onChange={e => setPromotionData({...promotionData, telefono: e.target.value})} placeholder="Ej: 71234567" style={{ border: '2px solid var(--gold)' }} />
                </div>

                <div style={{ display: 'flex', gap: 12, marginTop: 10 }}>
                  <button onClick={() => setAssignStep(1)} className="btn btn-outline" style={{ flex: 1 }}>Atrás</button>
                  <button onClick={handleFinalPromote} disabled={loading} className="btn btn-gold" style={{ flex: 2 }}>
                    {loading ? <Loader2 className="animate-spin" /> : <UserPlus size={18} />}
                    Habilitar Acceso
                  </button>
                </div>
              </div>
            )}
          </div>
        </div>
      )}

      {/* Modal - Editar Perfil de Administrador Existente */}
      {showEditProfileModal && selectedUser && (
        <div className="modal-overlay">
          <div className="modal" style={{ maxWidth: 450 }}>
            <div className="modal-header">
               <h2 style={{ fontWeight: 900 }}>Editar Perfil</h2>
               <button onClick={() => setShowEditProfileModal(false)}><X /></button>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16, marginTop: 10 }}>
                <div className="form-group">
                  <label className="label">Nombre(s)</label>
                  <input className="input" value={profileForm.nombre} onChange={e => setProfileForm({...profileForm, nombre: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="label">Apellido(s)</label>
                  <input className="input" value={profileForm.apellido} onChange={e => setProfileForm({...profileForm, apellido: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="label">Cédula de Identidad (CI)</label>
                  <input className="input" value={profileForm.ci} onChange={e => setProfileForm({...profileForm, ci: e.target.value})} />
                </div>
                <div className="form-group">
                  <label className="label">Teléfono</label>
                  <input className="input" type="tel" value={profileForm.telefono} onChange={e => setProfileForm({...profileForm, telefono: e.target.value})} />
                </div>

                <div style={{ display: 'flex', gap: 12, marginTop: 10 }}>
                  <button onClick={() => setShowEditProfileModal(false)} className="btn btn-outline" style={{ flex: 1 }}>Cancelar</button>
                  <button onClick={handleUpdateProfile} disabled={loading} className="btn btn-gold" style={{ flex: 2 }}>
                    {loading ? <Loader2 className="animate-spin" /> : <CheckCircle size={18} />}
                    Guardar Cambios
                  </button>
                </div>
            </div>
          </div>
        </div>
      )}

      {/* Modal - Permisos Granulares */}
      {showPermisosModal && selectedUser && (
        <div className="modal-overlay">
          <div className="modal" style={{ maxWidth: 600 }}>
            <div className="modal-header">
               <div>
                 <h2 style={{ fontWeight: 900 }}>Permisos: {selectedUser.nombre}</h2>
                 <p style={{ fontSize: 12, color: '#64748b' }}>CI: {selectedUser.ci} — {selectedUser.roles?.nombre || 'Administrador'}</p>
               </div>
               <button onClick={() => setShowPermisosModal(false)}><X /></button>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, marginBottom: 30 }}>
              {SECTIONS.map(section => {
                const Icon = section.icon
                const enabled = userPermisos[section.key] !== false
                return (
                  <div 
                    key={section.key}
                    onClick={() => setUserPermisos({ ...userPermisos, [section.key]: !enabled })}
                    style={{ 
                      padding: '16px', borderRadius: 20, border: `2px solid ${enabled ? '#1e293b' : '#e2e8f0'}`,
                      background: enabled ? '#f8fafc' : 'white', cursor: 'pointer',
                      display: 'flex', alignItems: 'center', gap: 12, transition: 'all 0.2s'
                    }}
                  >
                    <div style={{ 
                      padding: 10, background: enabled ? '#1e293b' : '#f1f5f9', 
                      color: enabled ? '#f5c518' : '#94a3b8', borderRadius: 12 
                    }}>
                      <Icon size={20} />
                    </div>
                    <div style={{ flex: 1 }}>
                      <div style={{ fontSize: 13, fontWeight: 800, color: enabled ? '#1e293b' : '#94a3b8' }}>{section.label}</div>
                      <div style={{ fontSize: 10, color: enabled ? '#64748b' : '#cbd5e1' }}>{enabled ? 'ACCESO TOTAL' : 'SIN ACCESO'}</div>
                    </div>
                    <div style={{ 
                      width: 20, height: 20, borderRadius: '50%', 
                      border: `2px solid ${enabled ? '#1e293b' : '#e2e8f0'}`,
                      background: enabled ? '#1e293b' : 'transparent',
                      display: 'flex', alignItems: 'center', justifyContent: 'center'
                    }}>
                      {enabled && <CheckCircle size={14} color="white" />}
                    </div>
                  </div>
                )
              })}
            </div>

            <div style={{ display: 'flex', gap: 12 }}>
                <button 
                  onClick={handleSavePermisos}
                  disabled={savingPermisos}
                  className="btn btn-gold" 
                  style={{ flex: 1, height: 48, borderRadius: 16, justifyContent: 'center' }}
                >
                  {savingPermisos ? <Loader2 className="animate-spin" /> : <Shield size={18} />}
                  Guardar Permisos
                </button>
                <button 
                  onClick={() => setShowPermisosModal(false)}
                  className="btn btn-outline" 
                  style={{ width: 120, height: 48, borderRadius: 16, justifyContent: 'center' }}
                >
                  Cancelar
                </button>
            </div>
          </div>
        </div>
      )}

    </div>
  )
}
