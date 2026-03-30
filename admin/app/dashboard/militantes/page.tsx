'use client'
import { useEffect, useState, useCallback } from 'react'
import { appCache, supabase, logAuditAction, safeMutation } from '@/lib/supabase'
import {
  Users, Plus, Search, Download,
  Edit2, Eye, X, Loader2, Phone, Mail,
  CreditCard, MapPin, Calendar, Shield
} from 'lucide-react'

type Militante = {
  id: string
  nombre: string
  apellido_paterno: string
  apellido_materno: string
  ci: string
  telefono: string
  email: string
  genero: string
  estado: string
  numero_carnet: string
  cargo_interno: string
  fecha_afiliacion: string
  direccion: string
  created_at: string
  recinto_id: number | null
  mesa_id: number | null
  es_admin: boolean
  recintos: { nombre: string } | null
  mesas: { numero: string } | null
}

const ESTADOS = ['activo', 'inactivo', 'suspendido', 'candidato']
const EMPTY_FORM = {
  nombre: '', apellido_paterno: '', apellido_materno: '',
  ci: '', telefono: '', email: '', genero: 'M',
  cargo_interno: '', direccion: '', estado: 'activo',
  recinto_id: null as number | null,
  mesa_id: null as number | null,
  es_admin: false,
}

// El CACHE ahora es global en lib/supabase.ts

export default function MilitantesPage() {
  const [militantes, setMilitantes] = useState<Militante[]>(appCache.militantes || [])
  const [total, setTotal] = useState(appCache.militantes?.length || 0)
  const [loading, setLoading] = useState(!appCache.militantes)
  const [search, setSearch] = useState('')
  const [filterEstado, setFilterEstado] = useState('')
  const [showModal, setShowModal] = useState(false)
  const [showView, setShowView] = useState(false)
  const [selected, setSelected] = useState<Militante | null>(null)
  const [editMode, setEditMode] = useState(false)
  const [saving, setSaving] = useState(false)
  const [successMsg, setSuccessMsg] = useState('')
  const [errorMsg, setErrorMsg] = useState('')
  const [form, setForm] = useState({ ...EMPTY_FORM })
  const [recintoSearch, setRecintoSearch] = useState('')
  const [showRecintoSuggestions, setShowRecintoSuggestions] = useState(false)
  const [mesas, setMesas] = useState<any[]>([])
  const [loadingMesas, setLoadingMesas] = useState(false)
  const [currentUserRole, setCurrentUserRole] = useState<string | null>(null)

  const fetchMilitantes = useCallback(async () => {
    // Si ya tenemos datos en caché, no bloqueamos la interfaz con un loader
    if (!appCache.militantes) setLoading(true)

    // Obtener el rol del usuario actual (Solo una vez)
    if (!currentUserRole) {
      try {
        const { data: userData, error: authError } = await supabase.auth.getUser()
        if (authError || !userData?.user) {
          console.error('Auth error in MilitantesPage:', authError)
          // No hacemos redirect aquí, el layout principal se encarga
          return
        }
        
        const { data: profile, error: profileError } = await supabase
          .from('usuarios')
          .select('roles(nombre)')
          .eq('id', userData.user.id)
          .single()

        if (profileError) {
          console.error('Profile fetch error:', profileError)
        } else if (profile) {
          setCurrentUserRole((profile as any).roles?.nombre)
        }
      } catch (err) {
        console.error('Unexpected auth error in MilitantesPage:', err)
      }
    }

    let query = supabase
      .from('militantes')
      .select('*, recintos(nombre), mesas(numero)', { count: 'exact' })
      .order('created_at', { ascending: false })
      .limit(50)

    if (search) query = query.or(`nombre.ilike.%${search}%,apellido_paterno.ilike.%${search}%,ci.ilike.%${search}%,numero_carnet.ilike.%${search}%`)
    if (filterEstado) query = query.eq('estado', filterEstado)

    const { data, count } = await query

    if (data) {
      setMilitantes(data)
      setTotal(count ?? 0)
      appCache.militantes = data
      appCache.militantesStats = { total: count ?? 0 }
    }
    setLoading(false)
  }, [search, filterEstado])

  const fetchRecintos = useCallback(async () => {
    if (appCache.recintos) return
    const { data: rows } = await supabase
      .from('recintos')
      .select(`
        id, nombre,
        zonas (
          municipios (
            nombre,
            provincias (nombre)
          )
        )
      `)
      .order('nombre')

    appCache.recintos = (rows ?? []).map((r: any) => ({
      id: r.id,
      nombre: r.nombre,
      municipio: r.zonas?.municipios?.nombre || '',
      provincia: r.zonas?.municipios?.provincias?.nombre || ''
    }))
  }, [])

  const fetchMesas = useCallback(async (recintoId: number) => {
    setLoadingMesas(true)
    const { data: mesasData } = await supabase
      .from('mesas')
      .select(`
        id, numero,
        militantes:militantes(count)
      `)
      .eq('recinto_id', recintoId)
      .order('numero')
    
    setMesas(mesasData || [])
    setLoadingMesas(false)
  }, [])

  useEffect(() => {
    if (form.recinto_id) {
      fetchMesas(form.recinto_id)
    } else {
      setMesas([])
    }
  }, [form.recinto_id, fetchMesas])

  useEffect(() => {
    fetchMilitantes()
    fetchRecintos()
  }, [fetchMilitantes, fetchRecintos])

  const openNew = () => {
    setEditMode(false)
    setForm({ ...EMPTY_FORM })
    setRecintoSearch('')
    setErrorMsg('')
    setShowModal(true)
  }

  const openView = (m: Militante) => {
    setSelected(m)
    setShowView(true)
  }

  const openEdit = (m: Militante) => {
    setSelected(m)
    setEditMode(true)
    setForm({
      nombre: m.nombre || '',
      apellido_paterno: m.apellido_paterno || '',
      apellido_materno: m.apellido_materno || '',
      ci: m.ci || '',
      telefono: m.telefono || '',
      email: m.email || '',
      genero: m.genero || 'M',
      cargo_interno: m.cargo_interno || '',
      direccion: m.direccion || '',
      estado: m.estado || 'activo',
      recinto_id: m.recinto_id,
      mesa_id: m.mesa_id,
      es_admin: m.es_admin || false,
    })
    setRecintoSearch(m.recintos?.nombre || '')
    setErrorMsg('')
    setShowModal(true)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setSaving(true)
    setErrorMsg('')
    if (editMode && selected) {
      // Usamos safeMutation para reintentos en caso de micro-cortes de red
      const { error } = await safeMutation(() => 
        supabase.from('militantes').update(form).eq('id', selected.id)
      )
      
      if (error) { 
        setErrorMsg(`Error de red: ${error.message}. Reintenta si persiste.`) 
      }
      else {
        // Log de auditoría para la edición
        logAuditAction('UPDATE', 'militantes', selected.id, { antes: selected, despues: form })

        // Si se activó es_admin, llamamos al RPC
        if (form.es_admin) {
          const { error: rpcError } = await supabase.rpc('crear_usuario_desde_militante', { m_id: selected.id })
          if (rpcError) console.error("Error al crear acceso:", rpcError)
        }
        setSuccessMsg('Militante actualizado correctamente')
        setShowModal(false)
        fetchMilitantes()
        setTimeout(() => setSuccessMsg(''), 3000)
      }
    } else {
      const { data, error } = await safeMutation(() => 
        supabase.from('militantes').insert([form]).select().single()
      )

      if (error) { 
        setErrorMsg(`Error al registrar: ${error.message}. Reintenta si persiste.`) 
      }
      else {
        // Log de auditoría para la creación
        if (data) logAuditAction('CREATE', 'militantes', data.id, { despues: form })

        // Si se activó es_admin, llamamos al RPC para el nuevo ID
        if (form.es_admin && data) {
          const { error: rpcError } = await supabase.rpc('crear_usuario_desde_militante', { m_id: data.id })
          if (rpcError) console.error("Error al crear acceso:", rpcError)
        }
        setSuccessMsg('Militante registrado correctamente')
        setShowModal(false)
        fetchMilitantes()
        setTimeout(() => setSuccessMsg(''), 3000)
        setForm({ ...EMPTY_FORM })
      }
    }
    setSaving(false)
  }

  const estadoBadge = (e: string) => {
    const map: Record<string, string> = {
      activo: 'badge-green', inactivo: 'badge-gray',
      suspendido: 'badge-red', candidato: 'badge-yellow'
    }
    return `badge ${map[e] ?? 'badge-gray'}`
  }

  const generoLabel = (g: string) => ({ M: 'Masculino', F: 'Femenino', O: 'Otro' }[g] ?? '—')

  return (
    <div>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24 }}>
        <div>
          <h1 style={{ fontSize: 22, fontWeight: 800, marginBottom: 6 }}>
            <Users size={22} style={{ display: 'inline', verticalAlign: 'middle', marginRight: 8 }} />
            Militantes
          </h1>
          <p style={{ fontSize: 14, color: 'var(--text-secondary)' }}>
            {total.toLocaleString()} registros totales en el padrón
          </p>
        </div>
        <button className="btn btn-gold" onClick={openNew}>
          <Plus size={17} /> Nuevo Militante
        </button>
      </div>

      {successMsg && (
        <div style={{ background: 'rgba(46,204,113,0.1)', border: '1px solid rgba(46,204,113,0.3)', borderRadius: 8, padding: '12px 16px', marginBottom: 16, fontSize: 13, color: 'var(--green)' }}>
          ✅ {successMsg}
        </div>
      )}

      {/* Filtros */}
      <div className="card" style={{ marginBottom: 16, padding: '14px 16px' }}>
        <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
          <div style={{ flex: 1, position: 'relative' }}>
            <Search size={16} style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
            <input className="input" style={{ paddingLeft: 38 }} placeholder="Buscar por nombre, CI, carnet..." value={search} onChange={e => setSearch(e.target.value)} />
          </div>
          <select className="input" style={{ width: 160 }} value={filterEstado} onChange={e => setFilterEstado(e.target.value)}>
            <option value="">Todos los estados</option>
            {ESTADOS.map(s => <option key={s} value={s}>{s.charAt(0).toUpperCase() + s.slice(1)}</option>)}
          </select>
          <button className="btn btn-outline" style={{ whiteSpace: 'nowrap' }}>
            <Download size={15} /> Exportar
          </button>
        </div>
      </div>

      {/* Tabla */}
      <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
        <div className="table-container" style={{ overflowX: 'auto' }}>
          {loading ? (
            <div style={{ padding: 40, textAlign: 'center', color: 'var(--text-secondary)' }}>
              <Loader2 size={24} className="animate-spin" style={{ display: 'inline' }} />
              <p style={{ marginTop: 12 }}>Cargando militantes...</p>
            </div>
          ) : militantes.length === 0 ? (
            <div style={{ padding: 40, textAlign: 'center', color: 'var(--text-secondary)' }}>
              <Users size={40} style={{ marginBottom: 12, opacity: 0.3 }} />
              <p>No se encontraron militantes.</p>
              <button className="btn btn-gold" style={{ marginTop: 16 }} onClick={openNew}>
                <Plus size={15} /> Registrar el primero
              </button>
            </div>
          ) : (
            <table style={{ tableLayout: 'fixed', width: '100%', minWidth: 1000 }}>
              <thead>
                <tr>
                  <th style={{ width: 140 }}>Carnet</th>
                  <th style={{ width: 280 }}>Nombre Completo</th>
                  <th style={{ width: 110 }}>C.I.</th>
                  <th style={{ width: 110 }}>Teléfono</th>
                  <th style={{ width: 220 }}>Recinto / Mesa</th>
                  <th style={{ width: 100 }}>Estado</th>
                  <th style={{ width: 110 }}>Afiliación</th>
                  <th style={{ width: 100 }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {militantes.map((m) => (
                  <tr key={m.id}>
                    <td>
                      <span style={{ fontFamily: 'monospace', fontSize: 13, color: 'var(--gold)' }}>
                        {m.numero_carnet || '—'}
                      </span>
                    </td>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 10, overflow: 'hidden' }}>
                        <div className="avatar" style={{ width: 28, height: 28, fontSize: 11, flexShrink: 0 }}>
                          {m.nombre?.[0]}{m.apellido_paterno?.[0]}
                        </div>
                        <div style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                          <div style={{ fontWeight: 600, fontSize: 13, textOverflow: 'ellipsis', overflow: 'hidden' }}>
                            {m.apellido_paterno} {m.apellido_materno} {m.nombre}
                          </div>
                          <div style={{ fontSize: 11, color: 'var(--text-secondary)', textOverflow: 'ellipsis', overflow: 'hidden' }}>
                            {m.email || '—'}
                          </div>
                        </div>
                      </div>
                    </td>
                    <td style={{ fontFamily: 'monospace', fontSize: 13 }}>{m.ci}</td>
                    <td style={{ fontSize: 13 }}>{m.telefono || '—'}</td>
                    <td>
                      <div style={{ fontWeight: 600, fontSize: 13 }}>
                        {m.recintos?.nombre || 'Sin recinto'}
                      </div>
                      <div style={{ fontSize: 11, color: 'var(--gold)', display: 'flex', alignItems: 'center', gap: 4, marginTop: 2, textOverflow: 'ellipsis', overflow: 'hidden', whiteSpace: 'nowrap' }}>
                        <MapPin size={10} />
                        {m.mesas?.numero ? `Mesa ${m.mesas.numero}` : 'Sin mesa'}
                      </div>
                    </td>
                    <td><span className={estadoBadge(m.estado)}>{m.estado}</span></td>
                    <td style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
                      {m.fecha_afiliacion ? new Date(m.fecha_afiliacion).toLocaleDateString('es-BO') : '—'}
                    </td>
                    <td>
                      <div style={{ display: 'flex', gap: 6 }}>
                        <button
                          className="btn btn-outline"
                          style={{ padding: '6px 10px' }}
                          title="Ver detalle"
                          onClick={() => openView(m)}
                        >
                          <Eye size={14} />
                        </button>
                        <button
                          className="btn btn-outline"
                          style={{ padding: '6px 10px' }}
                          title="Editar"
                          onClick={() => openEdit(m)}
                        >
                          <Edit2 size={14} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>
      </div>

      {/* ── MODAL VER DETALLE ── */}
      {showView && selected && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setShowView(false)}>
          <div className="modal" style={{ maxWidth: 560 }}>
            <div className="modal-header">
              <div>
                <h2 style={{ fontSize: 18, fontWeight: 700 }}>Detalle del Militante</h2>
                <p style={{ fontSize: 13, color: 'var(--text-secondary)' }}>Información completa del registro</p>
              </div>
              <button onClick={() => setShowView(false)} style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-secondary)' }}>
                <X size={20} />
              </button>
            </div>

            {/* Carnet banner */}
            <div style={{ background: 'linear-gradient(135deg,rgba(245,197,24,0.15),rgba(230,168,0,0.05))', border: '1px solid rgba(245,197,24,0.3)', borderRadius: 10, padding: '16px 20px', marginBottom: 20, display: 'flex', alignItems: 'center', gap: 16 }}>
              <div className="avatar" style={{ width: 56, height: 56, fontSize: 20 }}>
                {selected.nombre?.[0]}{selected.apellido_paterno?.[0]}
              </div>
              <div>
                <div style={{ fontSize: 20, fontWeight: 800 }}>
                  {selected.apellido_paterno} {selected.apellido_materno} {selected.nombre}
                </div>
                <div style={{ fontFamily: 'monospace', color: 'var(--gold)', fontSize: 15, marginTop: 4 }}>
                  {selected.numero_carnet || 'Sin carnet asignado'}
                </div>
                <span className={estadoBadge(selected.estado)} style={{ marginTop: 6, display: 'inline-block' }}>
                  {selected.estado}
                </span>
              </div>
            </div>

            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
              {[
                { icon: CreditCard, label: 'C.I.', value: selected.ci },
                { icon: Shield, label: 'Género', value: generoLabel(selected.genero) },
                { icon: Phone, label: 'Teléfono', value: selected.telefono || '—' },
                { icon: Mail, label: 'Correo', value: selected.email || '—' },
                {
                  icon: Shield, label: 'Cargo Interno', value: (() => {
                    try {
                      const p = JSON.parse(selected.cargo_interno);
                      return p && p.registro_empadronamiento ? `GPS Lat: ${p.latitud.toFixed(4)}, Lon: ${p.longitud.toFixed(4)}` : selected.cargo_interno;
                    } catch (e) { return selected.cargo_interno || '—' }
                  })()
                },
                { icon: Calendar, label: 'Fecha Afiliación', value: selected.fecha_afiliacion ? new Date(selected.fecha_afiliacion).toLocaleDateString('es-BO') : '—' },
                { icon: MapPin, label: 'Dirección', value: selected.direccion || '—' },
                { icon: Calendar, label: 'Registrado', value: new Date(selected.created_at).toLocaleDateString('es-BO') },
              ].map(({ icon: Icon, label, value }) => (
                <div key={label} style={{ background: 'var(--bg-secondary)', borderRadius: 8, padding: '12px 14px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 4 }}>
                    <Icon size={14} color="var(--gold)" />
                    <span style={{ fontSize: 11, color: 'var(--text-secondary)', textTransform: 'uppercase', letterSpacing: '0.05em' }}>{label}</span>
                  </div>
                  <div style={{ fontSize: 14, fontWeight: 600 }}>{value}</div>
                </div>
              ))}
            </div>

            <div style={{ display: 'flex', gap: 12, marginTop: 20, justifyContent: 'flex-end' }}>
              <button className="btn btn-outline" onClick={() => setShowView(false)}>Cerrar</button>
              <button className="btn btn-gold" onClick={() => { setShowView(false); openEdit(selected) }}>
                <Edit2 size={14} /> Editar
              </button>
            </div>
          </div>
        </div>
      )}

      {/* ── MODAL REGISTRO / EDICIÓN ── */}
      {showModal && (
        <div className="modal-overlay" onClick={e => e.target === e.currentTarget && setShowModal(false)}>
          <div className="modal">
            <div className="modal-header">
              <div>
                <h2 style={{ fontSize: 18, fontWeight: 700 }}>
                  {editMode ? 'Editar Militante' : 'Registrar Militante'}
                </h2>
                <p style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
                  {editMode ? `Modificando: ${selected?.numero_carnet}` : 'Carnet JACH-YYYY-XXXXXX generado automáticamente'}
                </p>
              </div>
              <button onClick={() => setShowModal(false)} style={{ background: 'none', border: 'none', cursor: 'pointer', color: 'var(--text-secondary)' }}>
                <X size={20} />
              </button>
            </div>

            {errorMsg && (
              <div style={{ background: 'rgba(230,57,70,0.1)', border: '1px solid rgba(230,57,70,0.3)', borderRadius: 8, padding: '12px 16px', marginBottom: 16, fontSize: 13, color: 'var(--red)' }}>
                {errorMsg}
              </div>
            )}

            <form onSubmit={handleSubmit}>
              <div className="form-grid">
                <div className="form-group">
                  <label className="label">Nombre *</label>
                  <input className="input" value={form.nombre} onChange={e => setForm({ ...form, nombre: e.target.value })} required placeholder="Ej: Juan Carlos" />
                </div>
                <div className="form-group">
                  <label className="label">Apellido Paterno *</label>
                  <input className="input" value={form.apellido_paterno} onChange={e => setForm({ ...form, apellido_paterno: e.target.value })} required placeholder="Ej: Mamani" />
                </div>
                <div className="form-group">
                  <label className="label">Apellido Materno</label>
                  <input className="input" value={form.apellido_materno} onChange={e => setForm({ ...form, apellido_materno: e.target.value })} placeholder="Ej: Quispe" />
                </div>
                <div className="form-group">
                  <label className="label">Cédula de Identidad *</label>
                  <input className="input" value={form.ci} onChange={e => setForm({ ...form, ci: e.target.value })} required placeholder="Ej: 12345678 OR" />
                </div>
                <div className="form-group">
                  <label className="label">Teléfono</label>
                  <input className="input" value={form.telefono} onChange={e => setForm({ ...form, telefono: e.target.value })} placeholder="Ej: 70000000" />
                </div>
                <div className="form-group">
                  <label className="label">Género</label>
                  <select className="input" value={form.genero} onChange={e => setForm({ ...form, genero: e.target.value })}>
                    <option value="M">Masculino</option>
                    <option value="F">Femenino</option>
                    <option value="O">Otro</option>
                  </select>
                </div>
                <div className="form-group">
                  <label className="label">Cargo Interno</label>
                  <input className="input" value={form.cargo_interno} onChange={e => setForm({ ...form, cargo_interno: e.target.value })} placeholder="Ej: Dirigente, Vocal..." />
                </div>
                <div className="form-group span-2" style={{ position: 'relative' }}>
                  <label className="label">Recinto Electoral (Buscador) *</label>
                  <div style={{ position: 'relative' }}>
                    <Search size={16} style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
                    <input
                      className="input"
                      style={{ paddingLeft: 38 }}
                      placeholder="Escribe el nombre del recinto o municipio..."
                      value={recintoSearch}
                      onChange={e => {
                        setRecintoSearch(e.target.value)
                        setShowRecintoSuggestions(true)
                      }}
                      onFocus={() => setShowRecintoSuggestions(true)}
                      onBlur={() => setTimeout(() => setShowRecintoSuggestions(false), 200)}
                    />
                  </div>
                  {showRecintoSuggestions && recintoSearch.length > 0 && (
                    <div className="card shadow-lg" style={{
                      position: 'absolute', top: '100%', left: 0, right: 0, zIndex: 100,
                      maxHeight: 200, overflowY: 'auto', padding: 4, marginTop: 4,
                      background: '#fff', border: '1px solid var(--border)'
                    }}>
                      {(appCache.recintos || [])
                        .filter(r =>
                          r.nombre.toLowerCase().includes(recintoSearch.toLowerCase()) ||
                          r.municipio.toLowerCase().includes(recintoSearch.toLowerCase())
                        )
                        .slice(0, 10)
                        .map(r => (
                          <div
                            key={r.id}
                            style={{ padding: '8px 12px', cursor: 'pointer', borderRadius: 6, fontSize: 13, borderBottom: '1px solid #f1f5f9' }}
                            onMouseDown={() => {
                              setForm({ ...form, recinto_id: r.id })
                              setRecintoSearch(r.nombre)
                              setShowRecintoSuggestions(false)
                            }}
                          >
                            <div style={{ fontWeight: 600 }}>{r.nombre}</div>
                            <div style={{ fontSize: 11, color: 'var(--text-secondary)' }}>{r.municipio} - {r.provincia}</div>
                          </div>
                        ))}
                    </div>
                  )}
                  {form.recinto_id && (
                    <div style={{ marginTop: 8, padding: '10px 12px', background: 'rgba(59,130,246,0.05)', borderRadius: 8, border: '1px solid rgba(59,130,246,0.1)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                      <div style={{ fontSize: 12 }}>
                        <span style={{ color: 'var(--blue)', fontWeight: 600 }}>{mesas.length} Mesas</span> disponibles en este recinto.
                        <div style={{ color: 'var(--text-secondary)', fontSize: 11, marginTop: 2 }}>
                          Cobertura: {mesas.filter(m => m.militantes?.[0]?.count > 0).length} de {mesas.length} mesas con delegado.
                        </div>
                      </div>
                    </div>
                  )}
                </div>

                {form.recinto_id && (
                  <div className="form-group fade-in">
                    <label className="label">Asignar Mesa *</label>
                    <select 
                      className="input" 
                      value={form.mesa_id || ''} 
                      onChange={e => setForm({ ...form, mesa_id: e.target.value ? parseInt(e.target.value) : null })}
                      required
                    >
                      <option value="">— Selecciona Mesa —</option>
                      {mesas.map(m => (
                        <option key={m.id} value={m.id}>
                          Mesa {m.numero} {m.militantes?.[0]?.count > 0 ? `(${m.militantes[0].count} asignados)` : '(Libre)'}
                        </option>
                      ))}
                    </select>
                  </div>
                )}
                <div className="form-group">
                  <label className="label">Estado</label>
                  <select className="input" value={form.estado} onChange={e => setForm({ ...form, estado: e.target.value })}>
                    {ESTADOS.map(s => <option key={s} value={s}>{s.charAt(0).toUpperCase() + s.slice(1)}</option>)}
                  </select>
                </div>

                {/* OPCIÓN SUPERADMIN PARA ASIGNAR ACCESO */}
                {currentUserRole === 'superadmin' && (
                  <div className="form-group span-2" style={{
                    marginTop: 8, padding: 16, background: 'rgba(245,197,24,0.05)',
                    borderRadius: 12, border: '1px dashed var(--gold)'
                  }}>
                    <label style={{ display: 'flex', alignItems: 'center', gap: 12, cursor: 'pointer' }}>
                      <input
                        type="checkbox"
                        style={{ width: 18, height: 18, accentColor: 'var(--gold)' }}
                        checked={form.es_admin}
                        onChange={e => setForm({ ...form, es_admin: e.target.checked })}
                      />
                      <div>
                        <div style={{ fontWeight: 700, fontSize: 13 }}>Habilitar Acceso Administrativo</div>
                        <div style={{ fontSize: 11, color: 'var(--text-secondary)' }}>
                          El usuario podrá entrar con su teléfono y la clave "jacha2026"
                        </div>
                      </div>
                    </label>
                  </div>
                )}
              </div>

              <div style={{ display: 'flex', gap: 12, marginTop: 24, justifyContent: 'flex-end' }}>
                <button type="button" className="btn btn-outline" onClick={() => setShowModal(false)}>Cancelar</button>
                <button type="submit" className="btn btn-gold" disabled={saving}>
                  {saving ? <Loader2 size={16} className="animate-spin" /> : <Plus size={16} />}
                  {saving ? 'Guardando...' : editMode ? 'Guardar Cambios' : 'Registrar Militante'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}
