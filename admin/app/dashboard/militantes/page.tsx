'use client'
import { useEffect, useState, useCallback } from 'react'
import { appCache, supabase, logAuditAction, safeMutation } from '@/lib/supabase'
import {
  Users, Plus, Search, Download, Edit2, Eye, X, Loader2, Phone, Mail,
  CreditCard, MapPin, Calendar, Shield, Briefcase, ShieldCheck, Lock, Settings,
  LayoutDashboard, Vote, ClipboardList, Map, FileText, Building2, UserCheck, FileDown, Trash2
} from 'lucide-react'
import * as XLSX from 'xlsx'

type Militante = {
  id: string
  nombre: string
  apellido_paterno: string
  apellido_materno: string
  ci: string
  telefono: string
  estado: string
  numero_carnet: string
  cargo_interno: string
  fecha_afiliacion: string
  created_at: string
  recinto_id: number | null
  mesa_id: number | null
  es_admin: boolean
  recintos: { 
    nombre: string,
    id: number,
    distrito: string | null,
    zonas: {
      municipios: {
        nombre: string,
        provincias: { nombre: string }
      }
    }
  } | null
  mesas: { numero: string } | null
  geodata_identidad?: { latitud: number, longitud: number, registro_empadronamiento: boolean } | null
  rol_electoral?: 'titular' | 'suplente'
}

const ESTADOS = ['activo', 'inactivo', 'suspendido', 'candidato']
const EMPTY_FORM = {
  nombre: '', apellido_paterno: '', apellido_materno: '',
  ci: '', telefono: '', 
  cargo_interno: '', estado: 'activo',
  recinto_id: null as number | null,
  mesa_id: null as number | null,
  rol_electoral: 'titular' as 'titular' | 'suplente',
}

const estadoBadge = (e: string) => {
  const map: Record<string, string> = {
    activo: 'badge-green', inactivo: 'badge-gray',
    suspendido: 'badge-red', candidato: 'badge-yellow'
  }
  return `badge ${map[e] ?? 'badge-gray'}`
}

// El CACHE ahora es global en lib/supabase.ts

export default function MilitantesPage() {
  const [militantes, setMilitantes] = useState<Militante[]>(appCache.militantes || [])
  const [total, setTotal] = useState(appCache.militantes?.length || 0)
  const [loading, setLoading] = useState(!appCache.militantes)
  const [search, setSearch] = useState('')
  const [filterEstado, setFilterEstado] = useState('')
  const [filterMunicipio, setFilterMunicipio] = useState('')
  const [filterDistrito, setFilterDistrito] = useState('')
  const [filterRecinto, setFilterRecinto] = useState<number | null>(null)
  const [municipiosList, setMunicipiosList] = useState<string[]>([])
  const [recintosDeMuni, setRecintosDeMuni] = useState<any[]>([])
  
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
  const [currentPage, setCurrentPage] = useState(1)
  const [currentUserRole, setCurrentUserRole] = useState<string | null>(null)
  const [exportingAll, setExportingAll] = useState(false)
  const [importing, setImporting] = useState(false)
  const [importStats, setImportStats] = useState<{ total: number, success: number, errors: string[] } | null>(null)

  // ── Inspección de Recinto ──
  const [inspectRecintoId, setInspectRecintoId] = useState<number | null>(null)
  const [inspectRecintoName, setInspectRecintoName] = useState('')
  const [inspectSearch, setInspectSearch] = useState('')
  const [showInspectSuggestions, setShowInspectSuggestions] = useState(false)
  const [inspectData, setInspectData] = useState<{ recinto: any, jefe: any | null, jefes: any[], mesas: any[] } | null>(null)
  const [loadingInspect, setLoadingInspect] = useState(false)
  
  const PAGE_SIZE = 50

  const fetchMilitantes = useCallback(async () => {
    // Si ya tenemos datos en caché, no bloqueamos la interfaz con un loader
    if (!appCache.militantes && currentPage === 1) setLoading(true)
    else if (currentPage > 1) setLoading(true)

    // Obtener el rol del usuario actual desde el cache global
    if (!currentUserRole) {
      if (appCache.userProfile) {
        setCurrentUserRole(appCache.userProfile.roles?.nombre || 'Administrador')
      } else {
        // Fallback si no está en cache aún
        supabase.auth.getUser().then(async ({ data: userData }: any) => {
          if (userData?.user) {
            const { data: profile } = await supabase
              .from('usuarios')
              .select('roles(nombre)')
              .eq('id', userData.user.id)
              .single()
            if (profile) setCurrentUserRole((profile as any).roles?.nombre)
          }
        })
      }
    }

    let query = supabase
      .from('v_militantes_detallados')
      .select('*', { count: 'exact' })
      .order('created_at', { ascending: false })
      .range((currentPage - 1) * PAGE_SIZE, currentPage * PAGE_SIZE - 1)

    const term = search.trim();
    if (term) query = query.or(`nombre_completo.ilike.%${term}%,ci.ilike.%${term}%,numero_carnet.ilike.%${term}%`)
    if (filterEstado) query = query.eq('estado', filterEstado)
    
    // Filtros Territoriales
    if (filterRecinto) {
      query = query.eq('recinto_id', filterRecinto)
    } else if (filterMunicipio) {
      // Si solo hay municipio, usamos el filtro por join!inner
      // Nota: necesitamos que el select incluya la relación para que funcione el filtro recursivo
      let recQuery = supabase
        .from('recintos')
        .select('id, zonas!inner(municipio_id, municipios!inner(nombre))')
        .eq('zonas.municipios.nombre', filterMunicipio)

      if (filterDistrito) {
        recQuery = recQuery.eq('distrito', filterDistrito)
      }
      
      const { data: recintosIds } = await recQuery
      
      const ids = (recintosIds || []).map(r => r.id)
      if (ids.length > 0) query = query.in('recinto_id', ids)
      else query = query.eq('recinto_id', -1) // No coincide nada
    }

    const { data, count } = await query

    if (data) {
      setMilitantes(data as any)
      setTotal(count ?? 0)
      if (currentPage === 1 && !search && !filterEstado && !filterMunicipio && !filterRecinto) {
        appCache.militantes = data as any
        appCache.militantesStats = { total: count ?? 0 }
      }
    }
    setLoading(false)
  }, [search, filterEstado, filterMunicipio, filterDistrito, filterRecinto, currentPage])

  const fetchRecintos = useCallback(async () => {
    const { data: rows } = await supabase
      .from('recintos')
      .select(`
        id, nombre, distrito,
        zonas (
          nombre,
          municipios (
            nombre,
            provincias (nombre)
          )
        )
      `)
      .order('nombre')

    if (rows) {
      appCache.recintos = rows.map((r: any) => ({
        id: r.id,
        nombre: r.nombre,
        distrito: r.distrito || '',
        localidad: r.zonas?.nombre || '',
        municipio: r.zonas?.municipios?.nombre || '',
        provincia: r.zonas?.municipios?.provincias?.nombre || ''
      }))
    }

    // Cargar municipios únicos directamente de la tabla municipios
    const { data: munis } = await supabase.from('municipios').select('nombre').order('nombre')
    if (munis) setMunicipiosList(munis.map(m => m.nombre))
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

  const fetchRecintoInspection = useCallback(async (recintoId: number) => {
    setLoadingInspect(true)
    setInspectData(null)

    const [{ data: recintoData }, { data: mesasData }, { data: jefesData }] = await Promise.all([
      supabase.from('recintos').select('id, nombre, zonas(municipios(nombre, provincias(nombre)))').eq('id', recintoId).single(),
      // Sin .order() para hacer ordenamiento numérico en cliente
      supabase.from('mesas').select('id, numero, militantes(*, recintos(nombre)), resultados_mesa(*)').eq('recinto_id', recintoId),
      // Traer TODOS los jefes (puede haber más de uno por recinto)
      supabase.from('militantes').select('*, recintos(nombre)').eq('recinto_id', recintoId).or('cargo_interno.ilike.%jefe%,cargo_interno.ilike.%Jefe%')
    ])

    const mesasOrdenadas = (mesasData || []).sort((a: any, b: any) => {
      // Ordenamiento numérico real (no alfabético)
      return parseInt(a.numero, 10) - parseInt(b.numero, 10)
    })

    const mesasConDelegados = mesasOrdenadas.map((mesa: any) => {
      // Excluir jefes de recinto de la lista de delegados de mesa
      const delegados = (mesa.militantes || []).filter((d: any) =>
        !d.cargo_interno?.toLowerCase().includes('jefe')
      )

      // Buscar titular: primero por rol_electoral, luego por descarte (primer no-suplente)
      const titular =
        delegados.find((d: any) => d.rol_electoral === 'titular') ||
        delegados.find((d: any) => d.rol_electoral !== 'suplente' && d.rol_electoral !== null) ||
        (delegados.length === 1 ? delegados[0] : null) ||
        null

      // Buscar suplente: solo por rol_electoral explícito
      const suplente =
        delegados.find((d: any) => d.rol_electoral === 'suplente') || null

      const estado: 'llena' | 'parcial' | 'vacia' =
        titular && suplente ? 'llena' : titular || suplente ? 'parcial' : 'vacia'

      const resultados = mesa.resultados_mesa && mesa.resultados_mesa.length > 0 ? mesa.resultados_mesa[0] : null;

      return { ...mesa, titular, suplente, estado, resultados }
    })

    // Tomar todos los jefes encontrados
    const jefesArray = Array.isArray(jefesData) ? jefesData : (jefesData ? [jefesData] : [])

    setInspectData({ recinto: recintoData, jefe: jefesArray[0] || null, jefes: jefesArray, mesas: mesasConDelegados })
    setLoadingInspect(false)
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

  // --- REALTIME PARA AUDITORÍA DE RECINTO ---
  useEffect(() => {
    if (!inspectRecintoId) return;

    let timer: NodeJS.Timeout;
    const debouncedRefresh = () => {
      clearTimeout(timer);
      timer = setTimeout(() => {
        fetchRecintoInspection(inspectRecintoId);
      }, 1500); // 1.5s para suavidad
    };

    const channel = supabase
      .channel(`inspection-realtime-${inspectRecintoId}`)
      .on(
        'postgres_changes',
        { 
          event: '*', 
          schema: 'public', 
          table: 'resultados_mesa' 
        },
        () => {
          debouncedRefresh();
        }
      )
      .subscribe();

    return () => {
      clearTimeout(timer);
      supabase.removeChannel(channel);
    };
  }, [inspectRecintoId, fetchRecintoInspection]);

  // Efecto para filtrar recintos cuando cambia el municipio
  useEffect(() => {
    if (filterMunicipio) {
      const filtered = (appCache.recintos || []).filter((r: any) => r.municipio === filterMunicipio)
      setRecintosDeMuni(filtered)
    } else {
      setRecintosDeMuni([])
    }
    setFilterDistrito('')
    setFilterRecinto(null)
    setCurrentPage(1)
  }, [filterMunicipio])

  // Efecto para filtrar recintos cuando cambia el distrito
  useEffect(() => {
    if (filterMunicipio && filterDistrito) {
      const filtered = (appCache.recintos || []).filter((r: any) => 
        r.municipio === filterMunicipio && r.distrito === filterDistrito
      )
      setRecintosDeMuni(filtered)
    } else if (filterMunicipio) {
      const filtered = (appCache.recintos || []).filter((r: any) => r.municipio === filterMunicipio)
      setRecintosDeMuni(filtered)
    }
    setFilterRecinto(null)
    setCurrentPage(1)
  }, [filterDistrito, filterMunicipio])

  const exportRecintoExcel = () => {
    if (!inspectData) return
    const recintoNombre = inspectData.recinto?.nombre || inspectRecintoName
    const municipio = (inspectData.recinto as any)?.zonas?.municipios?.nombre || ''
    const provincia = (inspectData.recinto as any)?.zonas?.municipios?.provincias?.nombre || ''
    const fechaHoy = new Date().toLocaleDateString('es-BO', { day: '2-digit', month: '2-digit', year: 'numeric' })
    const llenas = inspectData.mesas.filter((m: any) => m.estado === 'llena').length
    const parciales = inspectData.mesas.filter((m: any) => m.estado === 'parcial').length
    const vacias = inspectData.mesas.filter((m: any) => m.estado === 'vacia').length

    // Filas de encabezado informativo
    const header: any[][] = [
      ['JACHAJAKISA — Sistema Electoral 2026'],
      [],
      ['RECINTO:', recintoNombre],
      ['MUNICIPIO:', municipio],
      ['PROVINCIA:', provincia],
      ['FECHA DE DESCARGA:', fechaHoy],
      [],
      ['RESUMEN:', `${inspectData.mesas.length} mesas  |  ${llenas} completas  |  ${parciales} parciales  |  ${vacias} vacías`],
      ['JEFE(S) DE RECINTO:', (() => {
        const jefes = inspectData!.jefes || (inspectData!.jefe ? [inspectData!.jefe] : [])
        return jefes.length > 0
          ? jefes.map((j: any) => `${j.nombre} ${j.apellido_paterno} ${j.apellido_materno || ''}`.trim() + (j.telefono ? `  Tel: ${j.telefono}` : '')).join(' | ')
          : 'SIN ASIGNAR'
      })()],
      [],
      ['Mesa', 'C.I. Titular', 'Delegado Titular', 'Celular', 'Votos JACHA', 'Votos PATRIA', 'Blancos', 'Nulos', 'Estado de Acta', 'Estado de Asignación'],
    ]

    // Filas de mesas
    const mesaFilas: any[][] = inspectData.mesas.map((m: any) => [
      m.numero,
      m.titular?.ci || '',
      m.titular ? `${m.titular.nombre} ${m.titular.apellido_paterno} ${m.titular.apellido_materno || ''}`.trim() : '',
      m.titular?.telefono || '',
      m.resultados?.votos_jachajakisa ?? '-',
      m.resultados?.votos_patria ?? '-',
      m.resultados?.votos_blancos ?? '-',
      m.resultados?.votos_nulos ?? '-',
      (m.resultados?.estado || 'sin reporte') + (m.resultados?.observacion === 'REPORTADO POR JEFE' ? ' (Reporte de Jefe)' : ''),
      m.estado === 'llena' ? 'Completa' : m.estado === 'parcial' ? 'Parcial' : 'Vacía',
    ])

    const ws = XLSX.utils.aoa_to_sheet([...header, ...mesaFilas])

    // Fusionar celdas para que los encabezados largos no se corten (hasta 10 columnas = c: 9)
    ws['!merges'] = [
      { s: { r: 0, c: 0 }, e: { r: 0, c: 9 } },
      { s: { r: 2, c: 1 }, e: { r: 2, c: 9 } },
      { s: { r: 3, c: 1 }, e: { r: 3, c: 9 } },
      { s: { r: 4, c: 1 }, e: { r: 4, c: 9 } },
      { s: { r: 5, c: 1 }, e: { r: 5, c: 9 } },
      { s: { r: 7, c: 1 }, e: { r: 7, c: 9 } },
      { s: { r: 8, c: 1 }, e: { r: 8, c: 9 } }
    ]

    // Anchos exactos de columna para que el contenido encaje de la nueva forma (Votos incluidos)
    ws['!cols'] = [
      { wch: 8 },   // Mesa
      { wch: 12 },  // C.I. Titular
      { wch: 38 },  // Nombre Titular
      { wch: 12 },  // Cel. Titular
      { wch: 14 },  // Votos JACHA
      { wch: 14 },  // Votos PATRIA
      { wch: 10 },  // Blancos
      { wch: 10 },  // Nulos
      { wch: 15 },  // Estado de Acta
      { wch: 18 }   // Estado Asignación
    ]

    const wb = XLSX.utils.book_new()
    XLSX.utils.book_append_sheet(wb, ws, 'Recinto')
    const filename = `Recinto_${recintoNombre.replace(/[^a-zA-Z0-9]/g, '_')}_${municipio}.xlsx`
    
    // Generar descarga robusta con Blob
    const wbout = XLSX.write(wb, { bookType: 'xlsx', type: 'array' })
    const blob = new Blob([wbout], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' })
    const url = window.URL.createObjectURL(blob)
    const a = document.createElement('a')
    a.href = url
    a.download = filename
    document.body.appendChild(a)
    a.click()
    window.URL.revokeObjectURL(url)
    document.body.removeChild(a)
  }

  const closeInspect = () => {
    setInspectRecintoId(null)
    setInspectRecintoName('')
    setInspectSearch('')
    setInspectData(null)
  }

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
      cargo_interno: (typeof m.cargo_interno === 'object' || String(m.cargo_interno).startsWith('{')) ? '' : (m.cargo_interno || ''),
      estado: m.estado || 'activo',
      recinto_id: m.recinto_id,
      mesa_id: m.mesa_id,
      rol_electoral: (m.rol_electoral as any) || 'titular',
    })
    setRecintoSearch(m.recintos?.nombre || '')
    setErrorMsg('')
    setShowModal(true)
  }
  
  const openAssign = (mesaId: number | null, rol: 'titular' | 'suplente') => {
    setSelected(null)
    setEditMode(false)
    setForm({
      ...EMPTY_FORM,
      recinto_id: inspectRecintoId,
      mesa_id: mesaId,
      rol_electoral: rol,
      cargo_interno: mesaId === null ? 'Jefe de Recinto' : ''
    })
    // Pre-llenar el buscador de recinto con el nombre del recinto actual
    const recintoNombre = inspectData?.recinto?.nombre || ''
    setRecintoSearch(recintoNombre)
    setErrorMsg('')
    setShowModal(true)
  }

  const handleDelete = async (m: Militante) => {
    if (!window.confirm(`¿Estás seguro de que deseas ELIMINAR a ${m.nombre} ${m.apellido_paterno}? Esta acción no se puede deshacer.`)) {
      return
    }

    setSaving(true)
    setErrorMsg('')

    try {
      const { error } = await safeMutation(() => 
        supabase.from('militantes').delete().eq('id', m.id)
      )

      if (error) {
        setErrorMsg(error.message || 'Error al eliminar el registro.')
      } else {
        logAuditAction('DELETE', 'militantes', m.id, { antes: m })
        setSuccessMsg('Militante eliminado correctamente')
        fetchMilitantes()
        if (inspectRecintoId) fetchRecintoInspection(inspectRecintoId)
        setTimeout(() => setSuccessMsg(''), 3000)
      }
    } catch (err: any) {
      setErrorMsg(`Error: ${err.message}`)
    } finally {
      setSaving(false)
    }
  }

  const handleImportExcel = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0]
    if (!file) return

    setImporting(true)
    setImportStats(null)
    setErrorMsg('')
    
    try {
      const data = await file.arrayBuffer()
      const workbook = XLSX.read(data)
      const worksheet = workbook.Sheets[workbook.SheetNames[0]]
      const rows: any[] = XLSX.utils.sheet_to_json(worksheet)

      if (rows.length === 0) {
        throw new Error('El archivo está vacío.')
      }

      // 1. Obtener todos los recintos si no están en cache
      if (!appCache.recintos || appCache.recintos.length === 0) {
        await fetchRecintos()
      }

      const results = { total: rows.length, success: 0, errors: [] as string[] }
      const batch: any[] = []

      // 2. Procesar filas (Mapeo flexible)
      for (const row of rows) {
        try {
          // Normalizar llaves del row para búsqueda flexible
          const normalizedRow: any = {}
          Object.keys(row).forEach(k => normalizedRow[k.toUpperCase().trim()] = row[k])

          const nombre = normalizedRow['NOMBRE'] || normalizedRow['NOMBRES'] || ''
          const apPaterno = normalizedRow['APELLIDO PATERNO'] || normalizedRow['PATERNO'] || normalizedRow['APELLIDO'] || ''
          const apMaterno = normalizedRow['APELLIDO MATERNO'] || normalizedRow['MATERNO'] || ''
          const ci = String(normalizedRow['CI'] || normalizedRow['CARNET'] || normalizedRow['CEDULA'] || '').trim()

          if (!nombre || !ci) {
            results.errors.push(`Fila omitida: Falta nombre o CI.`)
            continue
          }

          // Resolver Recinto
          let recintoId = null
          const recintoNombre = normalizedRow['RECINTO'] || ''
          if (recintoNombre) {
            const found = (appCache.recintos || []).find((r: any) => 
              r.nombre.toUpperCase().includes(String(recintoNombre).toUpperCase().trim())
            )
            if (found) recintoId = found.id
          }

          // Resolver Mesa (Si hay recinto)
          let mesaId = null
          const mesaNum = String(normalizedRow['MESA'] || normalizedRow['MESAS'] || '').replace(/[^0-9]/g, '')
          if (recintoId && mesaNum) {
            // Fetch rápido de mesas de este recinto si no están
            const { data: mesasData } = await supabase
              .from('mesas')
              .select('id, numero')
              .eq('recinto_id', recintoId)
              .eq('numero', mesaNum)
              .single()
            if (mesasData) mesaId = mesasData.id
          }

          const cargo = normalizedRow['CARGO'] || normalizedRow['CARGO INTERNO'] || ''
          const rol = String(normalizedRow['ROL'] || normalizedRow['TIPO'] || '').toLowerCase().includes('suplente') ? 'suplente' : 'titular'

          batch.push({
            nombre,
            apellido_paterno: apPaterno,
            apellido_materno: apMaterno,
            ci,
            telefono: String(normalizedRow['TELEFONO'] || normalizedRow['CELULAR'] || ''),
            email: normalizedRow['EMAIL'] || normalizedRow['CORREO'] || '',
            profesion: normalizedRow['PROFESION'] || normalizedRow['OCUPACION'] || '',
            cargo_interno: cargo,
            recinto_id: recintoId,
            mesa_id: mesaId,
            rol_electoral: rol,
            estado: 'activo'
          })
          results.success++
        } catch (err: any) {
          results.errors.push(`Error en fila ${batch.length + 1}: ${err.message}`)
        }
      }

      // 3. Insertar en lotes
      if (batch.length > 0) {
        const { error } = await supabase.from('militantes').insert(batch)
        if (error) throw error
        
        logAuditAction('IMPORT', 'militantes', 'batch', { count: batch.length })
        setSuccessMsg(`Importación exitosa: ${results.success} militantes registrados.`)
        fetchMilitantes()
      }
      
      setImportStats(results)
    } catch (err: any) {
      console.error(err)
      setErrorMsg(`Error al importar: ${err.message}`)
    } finally {
      setImporting(false)
      // Reset input
      e.target.value = ''
    }
  }

  const exportAllMilitantesExcel = async () => {
    setExportingAll(true)
    setErrorMsg('')
    try {
      // 1. Fetch ALL data with hierarchy
      const { data, error } = await supabase
        .from('militantes')
        .select('*, recintos(nombre, zonas(municipios(nombre, provincias(nombre)))), mesas(numero)')
        .order('created_at', { ascending: false })
      
      if (error) throw error
      if (!data || data.length === 0) throw new Error('No hay datos para exportar.')

      // 2. Format columns
      const reportData = data.map(m => ({
        'CARNET': m.numero_carnet || '—',
        'NOMBRE': m.nombre || '—',
        'APELLIDO PATERNO': m.apellido_paterno || '—',
        'APELLIDO MATERNO': m.apellido_materno || '—',
        'C.I.': m.ci || '—',
        'TELÉFONO': m.telefono || '—',
        'PROVINCIA': (m.recintos as any)?.zonas?.municipios?.provincias?.nombre || '—',
        'MUNICIPIO': (m.recintos as any)?.zonas?.municipios?.nombre || '—',
        'RECINTO': (m.recintos as any)?.nombre || '—',
        'MESA': (m.mesas as any)?.numero || '—',
        'CARGO INTERNO': m.cargo_interno || '—',
        'ROL ELECTORAL': m.rol_electoral || 'titular',
        'ESTADO': m.estado || '—',
        'FECHA AFILIACIÓN': m.fecha_afiliacion ? new Date(m.fecha_afiliacion).toLocaleDateString('es-BO') : '—',
        'FECHA REGISTRO': new Date(m.created_at).toLocaleDateString('es-BO')
      }))

      // 3. Generate Excel
      const ws = XLSX.utils.json_to_sheet(reportData)
      const wb = XLSX.utils.book_new()
      XLSX.utils.book_append_sheet(wb, ws, 'Militantes_Completo')
      
      // Anchos de columna
      ws['!cols'] = [
        { wch: 15 }, { wch: 20 }, { wch: 20 }, { wch: 20 }, { wch: 12 }, 
        { wch: 12 }, { wch: 15 }, { wch: 15 }, { wch: 30 }, { wch: 10 },
        { wch: 20 }, { wch: 15 }, { wch: 10 }, { wch: 15 }, { wch: 15 }
      ]

      const dateStr = new Date().toISOString().split('T')[0]
      const filename = `Padron_Militantes_Completo_${dateStr}.xlsx`
      
      // Generar descarga robusta con Blob
      const wbout = XLSX.write(wb, { bookType: 'xlsx', type: 'array' })
      const blob = new Blob([wbout], { type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' })
      const url = window.URL.createObjectURL(blob)
      const a = document.createElement('a')
      a.href = url
      a.download = filename
      document.body.appendChild(a)
      a.click()
      window.URL.revokeObjectURL(url)
      document.body.removeChild(a)
      
      logAuditAction('EXPORT', 'militantes', 'all', { count: data.length })
      setSuccessMsg('Exportación completada exitosamente.')
      setTimeout(() => setSuccessMsg(''), 3000)
    } catch (err: any) {
      console.error(err)
      setErrorMsg(`Error al exportar: ${err.message}`)
    } finally {
      setExportingAll(false)
    }
  }

  const [exportingDistrict, setExportingDistrict] = useState<string | null>(null)

  const exportDistrictExcel = async (distrito: string) => {
    setExportingDistrict(distrito)
    try {
      // 1. Fetch all recintos of this district in Oruro (muni 1)
      const { data: recintosData, error: recError } = await supabase
        .from('recintos')
        .select(`
          id, nombre, distrito,
          zonas!inner ( municipios!inner ( nombre ) )
        `)
        .eq('zonas.municipios.nombre', 'Oruro')
        .eq('distrito', distrito)
        .order('nombre')

      if (recError) throw recError
      if (!recintosData || recintosData.length === 0) throw new Error(`No hay recintos en el ${distrito}.`)

      const recintoIds = recintosData.map(r => r.id)

      // 2. Fetch all personnel for these recintos
      const { data: personnel, error: pError } = await supabase
        .from('militantes')
        .select('*, recintos(nombre), mesas(numero)')
        .in('recinto_id', recintoIds)
        .order('nombre')

      if (pError) throw pError

      const exportData: any[] = []

      recintosData.forEach(rec => {
        const recintoPersonnel = (personnel || []).filter(p => p.recinto_id === rec.id)
        
        // Header del recinto
        exportData.push({
          'DISTRITO': distrito,
          'RECINTO': rec.nombre,
          'CARGO': 'INFRAESTRUCTURA',
          'DATOS': `RESUMEN: ${recintoPersonnel.length} personas asignadas`
        })

        // Lista de personas
        recintoPersonnel.forEach(p => {
          exportData.push({
            'DISTRITO': distrito,
            'RECINTO': rec.nombre,
            'N° MESA': p.mesas?.numero || 'JEFE',
            'CARGO': p.cargo_interno || (p.mesa_id ? `Delegado ${p.rol_electoral || 'titular'}` : 'Jefe de Recinto'),
            'C.I. CARNET': p.ci || '—',
            'NOMBRES COMPLETOS': `${p.nombre} ${p.apellido_paterno} ${p.apellido_materno || ''}`.trim(),
            'CELULAR': p.telefono || '—'
          })
        })
        exportData.push({}) // Espacio
      })

      const ws = XLSX.utils.json_to_sheet(exportData)
      const wb = XLSX.utils.book_new()
      XLSX.utils.book_append_sheet(wb, ws, distrito)

      const wscols = [
        { wch: 15 }, { wch: 35 }, { wch: 10 }, { wch: 25 }, { wch: 15 }, { wch: 35 }, { wch: 15 }
      ]
      ws['!cols'] = wscols

      XLSX.writeFile(wb, `Planilla_Oruro_${distrito.replace(' ', '_')}_2026.xlsx`)
      setSuccessMsg(`Excel del ${distrito} generado correctamente.`)
      setTimeout(() => setSuccessMsg(''), 3000)
    } catch (err: any) {
      alert(err.message)
    } finally {
      setExportingDistrict(null)
    }
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setSaving(true)
    setErrorMsg('')

    // --- VALIDACIÓN DE MESA OCUPADA ---
    if (form.mesa_id && form.rol_electoral) {
      const { data: ocupada } = await supabase
        .from('militantes')
        .select('id, nombre, apellido_paterno')
        .eq('mesa_id', form.mesa_id)
        .eq('rol_electoral', form.rol_electoral)
        .neq('id', editMode && selected ? selected.id : '')
        .maybeSingle();

      if (ocupada) {
        setErrorMsg(`⚠️ Esta mesa ya cuenta con un ${form.rol_electoral} asignado (${ocupada.nombre} ${ocupada.apellido_paterno}).`);
        setSaving(false);
        return;
      }
    }
    if (editMode && selected) {
      // Limpiar objeto para evitar enviar campos inexistentes o nulos innecesarios
      const cleanedForm = Object.fromEntries(
        Object.entries(form).filter(([_, v]) => v !== undefined)
      );

      const { error } = await safeMutation(() => 
        supabase.from('militantes').update(cleanedForm).eq('id', selected.id)
      )
      
      if (error) { 
        setErrorMsg(error.message || 'Error al actualizar el registro.'); 
      }
      else {
        logAuditAction('UPDATE', 'militantes', selected.id, { antes: selected, despues: form })
        setSuccessMsg('Militante actualizado correctamente')
        setShowModal(false)
        fetchMilitantes()
        // SI ESTAMOS EN INSPECCIÓN, RECARGAR TAMBIÉN
        if (inspectRecintoId) fetchRecintoInspection(inspectRecintoId)
        setTimeout(() => setSuccessMsg(''), 3000)
      }
    } else {
      const cleanedForm = Object.fromEntries(
        Object.entries(form).filter(([_, v]) => v !== undefined)
      );

      const { data, error } = await safeMutation(() => 
        supabase.from('militantes').insert([cleanedForm]).select().single()
      )

      if (error) { 
        setErrorMsg(error.message || 'Error al registrar el militante.'); 
      }
      else {
        if (data) logAuditAction('CREATE', 'militantes', data.id, { despues: form })
        setSuccessMsg('Militante registrado correctamente')
        setShowModal(false)
        fetchMilitantes()
        // SI ESTAMOS EN INSPECCIÓN, RECARGAR TAMBIÉN
        if (inspectRecintoId) fetchRecintoInspection(inspectRecintoId)
        setTimeout(() => setSuccessMsg(''), 3000)
        setForm({ ...EMPTY_FORM })
      }
    }
    setSaving(false)
  }



  // Función ya no necesaria pero se mantiene por compatibilidad si hay refs
  const generoLabel = (g: string) => ({ M: 'Masculino', F: 'Femenino', O: 'Otro' }[g] ?? '—')

  return (
    <div>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24, flexWrap: 'wrap', gap: 16 }}>
        <div>
          <h1 style={{ fontSize: 22, fontWeight: 800, marginBottom: 6 }}>
            <Users size={22} style={{ display: 'inline', verticalAlign: 'middle', marginRight: 8 }} />
            Militantes
          </h1>
          <p style={{ fontSize: 14, color: 'var(--text-secondary)' }}>
            {total.toLocaleString()} registros totales en el padrón
          </p>
        </div>
        <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
          {/* BOTONES DE DISTRITO */}
          <div style={{ display: 'flex', gap: 6, background: 'rgba(255,255,255,0.7)', padding: '6px 10px', borderRadius: 16, border: '1px solid var(--border)', boxShadow: '0 4px 12px rgba(0,0,0,0.03)', flexWrap: 'wrap' }}>
            {[
              { id: 'DISTRITO 1', label: 'D1', color: '#3B82F6' },
              { id: 'DISTRITO 2', label: 'D2', color: '#10B981' },
              { id: 'DISTRITO 3', label: 'D3', color: '#F59E0B' },
              { id: 'DISTRITO 4', label: 'D4', color: '#EF4444' },
              { id: 'DISTRITO 5', label: 'D5', color: '#8B5CF6' }
            ].map((d) => (
              <button 
                key={d.id} 
                className="btn-icon" 
                style={{ 
                  width: 38, 
                  height: 38, 
                  fontSize: 12, 
                  fontWeight: 900, 
                  borderRadius: 10, 
                  background: exportingDistrict === d.id ? d.color : 'white', 
                  color: exportingDistrict === d.id ? 'white' : d.color,
                  border: `2px solid ${d.color}33`,
                  transition: 'all 0.2s cubic-bezier(0.4, 0, 0.2, 1)',
                  boxShadow: exportingDistrict === d.id ? `0 4px 12px ${d.color}44` : 'none',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center'
                }}
                onMouseEnter={(e) => {
                  if (exportingDistrict !== d.id) {
                    e.currentTarget.style.background = `${d.color}11`
                    e.currentTarget.style.transform = 'translateY(-2px)'
                  }
                }}
                onMouseLeave={(e) => {
                  if (exportingDistrict !== d.id) {
                    e.currentTarget.style.background = 'white'
                    e.currentTarget.style.transform = 'translateY(0)'
                  }
                }}
                onClick={() => exportDistrictExcel(d.id)}
                title={`Descargar planilla del ${d.id}`}
                disabled={!!exportingDistrict}
              >
                {exportingDistrict === d.id ? <Loader2 size={16} className="animate-spin" /> : d.label}
              </button>
            ))}
          </div>

          <label className={`btn btn-outline ${importing ? 'disabled' : ''}`} style={{ cursor: 'pointer', borderColor: 'var(--blue)', color: 'var(--blue)' }}>
            {importing ? <Loader2 size={17} className="animate-spin" /> : <FileText size={17} />}
            {importing ? 'Importando...' : 'Importar Excel'}
            <input type="file" hidden accept=".xlsx,.xls" onChange={handleImportExcel} disabled={importing} />
          </label>
          <button className="btn btn-gold" onClick={openNew}>
            <Plus size={17} /> Nuevo Militante
          </button>
        </div>
      </div>

      {successMsg && (
        <div style={{ background: 'rgba(46,204,113,0.1)', border: '1px solid rgba(46,204,113,0.3)', borderRadius: 8, padding: '12px 16px', marginBottom: 16, fontSize: 13, color: 'var(--green)' }}>
          ✅ {successMsg}
        </div>
      )}

      {/* Filtros */}
      <div className="card" style={{ marginBottom: 16, padding: '14px 16px' }}>
        <div style={{ display: 'flex', gap: 12, alignItems: 'center', flexWrap: 'wrap' }}>
          <div style={{ flex: '1 1 200px', position: 'relative', minWidth: '200px' }}>
            <Search size={16} style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
            <input className="input" style={{ width: '100%', paddingLeft: 38 }} placeholder="Buscar por nombre, CI..." value={search || ''} onChange={e => { setSearch(e.target.value); setCurrentPage(1); }} />
          </div>

          <select className="input" style={{ flex: '1 1 140px', minWidth: '140px' }} value={filterMunicipio || ''} onChange={e => setFilterMunicipio(e.target.value)}>
            <option value="">Municipio...</option>
            {municipiosList.map(m => <option key={m} value={m}>{m}</option>)}
          </select>

          {filterMunicipio === 'Oruro' && (
            <select className="input" style={{ flex: '1 1 110px', minWidth: '110px', color: 'var(--blue)', fontWeight: 800, background: 'rgba(59,130,246,0.05)' }} value={filterDistrito || ''} onChange={e => setFilterDistrito(e.target.value)}>
              <option value="">Distrito...</option>
              <option value="DISTRITO 1">D1</option>
              <option value="DISTRITO 2">D2</option>
              <option value="DISTRITO 3">D3</option>
              <option value="DISTRITO 4">D4</option>
              <option value="DISTRITO 5">D5</option>
            </select>
          )}

          <select className="input" style={{ flex: '1 1 160px', minWidth: '160px' }} value={filterRecinto || ''} onChange={e => setFilterRecinto(e.target.value ? parseInt(e.target.value) : null)} disabled={!filterMunicipio}>
            <option value="">{filterMunicipio ? 'Recinto...' : '— Elige Muni —'}</option>
            {recintosDeMuni.map(r => <option key={r.id} value={r.id}>{r.nombre}</option>)}
          </select>


          <button 
            className={`btn btn-outline ${exportingAll ? 'disabled' : ''}`} 
            style={{ flex: '1 1 auto', minWidth: 'fit-content', whiteSpace: 'nowrap' }}
            onClick={exportAllMilitantesExcel}
            disabled={exportingAll}
          >
            {exportingAll ? <Loader2 size={15} className="animate-spin" /> : <Download size={15} />}
            {exportingAll ? 'Generando...' : 'Exportar Todo'}
          </button>
        </div>

        {/* Fila 2: Inspección de Recinto */}
        <div style={{ marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--border)', display: 'flex', gap: 10, alignItems: 'center', flexWrap: 'wrap' }}>
          <Building2 size={15} style={{ color: 'var(--gold)', flexShrink: 0 }} />
          <span style={{ fontSize: 12, color: 'var(--text-secondary)', whiteSpace: 'nowrap', fontWeight: 600 }}>Cargar mesas:</span>
          <div style={{ flex: 1, position: 'relative' }}>
            <Search size={14} style={{ position: 'absolute', left: 10, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
            <input
              className="input"
              style={{ paddingLeft: 32, fontSize: 13 }}
              placeholder="Busca un recinto para ver sus mesas y delegados asignados..."
              value={inspectSearch}
              onChange={e => { setInspectSearch(e.target.value); setShowInspectSuggestions(true) }}
              onFocus={() => setShowInspectSuggestions(true)}
              onBlur={() => setTimeout(() => setShowInspectSuggestions(false), 200)}
            />
            {showInspectSuggestions && inspectSearch.length > 1 && (
              <div style={{ position: 'absolute', top: '100%', left: 0, right: 0, zIndex: 200, maxHeight: 220, overflowY: 'auto', marginTop: 4, background: '#fff', border: '1px solid var(--border)', borderRadius: 8, boxShadow: '0 8px 24px rgba(0,0,0,0.12)' }}>
                {(appCache.recintos || []).filter(r =>
                  r.nombre.toLowerCase().includes(inspectSearch.toLowerCase()) ||
                  r.municipio.toLowerCase().includes(inspectSearch.toLowerCase()) ||
                  r.localidad.toLowerCase().includes(inspectSearch.toLowerCase()) ||
                  r.distrito.toLowerCase().includes(inspectSearch.toLowerCase())
                ).slice(0, 12).map(r => (
                  <div
                    key={r.id}
                    style={{ padding: '9px 14px', cursor: 'pointer', borderBottom: '1px solid #f1f5f9', fontSize: 13, display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}
                    onMouseDown={() => {
                      setInspectRecintoId(r.id)
                      setInspectRecintoName(r.nombre)
                      setInspectSearch(r.nombre)
                      setShowInspectSuggestions(false)
                      fetchRecintoInspection(r.id)
                    }}
                  >
                    <div>
                      <div style={{ fontWeight: 600 }}>{r.nombre}</div>
                      <div style={{ fontSize: 11, color: 'var(--text-secondary)' }}>
                        {r.municipio} {r.municipio === 'Oruro' && r.distrito ? `— ${r.distrito}` : (r.localidad ? `— ${r.localidad}` : '')}
                      </div>
                    </div>
                    <Building2 size={13} style={{ color: 'var(--text-secondary)', opacity: 0.4 }} />
                  </div>
                ))}
                {(appCache.recintos || []).filter(r =>
                  r.nombre.toLowerCase().includes(inspectSearch.toLowerCase()) ||
                  r.municipio.toLowerCase().includes(inspectSearch.toLowerCase())
                ).length === 0 && (
                  <div style={{ padding: '12px 14px', fontSize: 13, color: 'var(--text-secondary)' }}>Sin resultados para "{inspectSearch}"</div>
                )}
              </div>
            )}
          </div>
          {inspectRecintoId && (
            <button className="btn btn-outline" style={{ whiteSpace: 'nowrap', fontSize: 12, color: 'var(--red)', borderColor: 'rgba(230,57,70,0.3)' }} onClick={closeInspect}>
              <X size={13} /> Cerrar vista
            </button>
          )}
        </div>
      </div>

      {/* ── CONTENIDO PRINCIPAL ── */}
      {inspectRecintoId ? (
        /* ── MODO INSPECCIÓN DE RECINTO ── */
        <div className="card" style={{ padding: 0, overflow: 'hidden' }}>
          {/* Header */}
          <div style={{ background: 'linear-gradient(135deg,rgba(245,197,24,0.08),rgba(59,130,246,0.06))', borderBottom: '1px solid var(--border)', padding: '16px 20px', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
              <div style={{ width: 40, height: 40, borderRadius: 10, background: 'rgba(245,197,24,0.15)', border: '1px solid rgba(245,197,24,0.3)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Building2 size={18} color="var(--gold)" />
              </div>
              <div>
                <div style={{ fontWeight: 800, fontSize: 16 }}>{inspectData?.recinto?.nombre || inspectRecintoName}</div>
                <div style={{ fontSize: 12, color: 'var(--text-secondary)', marginTop: 2 }}>
                  {(inspectData?.recinto as any)?.zonas?.municipios?.nombre || ''}
                  {(inspectData?.recinto as any)?.zonas?.nombre ? ` — ${(inspectData?.recinto as any)?.zonas?.nombre}` : ''}
                  {(inspectData?.recinto as any)?.distrito ? ` — ${(inspectData?.recinto as any)?.distrito}` : ''}
                  {(inspectData?.recinto as any)?.zonas?.municipios?.provincias?.nombre ? ` (${(inspectData?.recinto as any)?.zonas?.municipios?.provincias?.nombre})` : ''}
                </div>
              </div>
            </div>
            <div style={{ display: 'flex', gap: 12, alignItems: 'center' }}>
              {inspectData && (
                <div style={{ fontSize: 12, color: 'var(--text-secondary)', textAlign: 'right' }}>
                  <span style={{ fontWeight: 700, color: 'var(--blue)', fontSize: 17 }}>{inspectData.mesas.length}</span> mesas ·{' '}
                  <span style={{ color: 'var(--green)', fontWeight: 600 }}>{inspectData.mesas.filter(m => m.estado === 'llena').length} completas</span> ·{' '}
                  <span style={{ color: 'var(--gold)', fontWeight: 600 }}>{inspectData.mesas.filter(m => m.estado === 'parcial').length} parciales</span> ·{' '}
                  <span style={{ color: 'var(--red)', fontWeight: 600 }}>{inspectData.mesas.filter(m => m.estado === 'vacia').length} vacías</span>
                </div>
              )}
              <button className="btn btn-outline" style={{ fontSize: 12 }} onClick={closeInspect}><X size={13} /> Volver a la lista</button>
            </div>
          </div>

          {loadingInspect ? (
            <div style={{ padding: 48, textAlign: 'center' }}><Loader2 size={28} className="animate-spin" style={{ display: 'inline', color: 'var(--gold)' }} /><p style={{ marginTop: 12, color: 'var(--text-secondary)' }}>Cargando datos del recinto...</p></div>
          ) : inspectData ? (
            <div>
              {/* Jefe(s) de Recinto */}
              <div style={{ padding: '12px 20px', background: (inspectData.jefes?.length > 0) ? 'rgba(46,204,113,0.05)' : 'rgba(230,57,70,0.04)', borderBottom: '1px solid var(--border)' }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 10, flexWrap: 'wrap' }}>
                  <UserCheck size={16} color={(inspectData.jefes?.length > 0) ? 'var(--green)' : 'var(--red)'} style={{ flexShrink: 0 }} />
                  <span style={{ fontWeight: 700, fontSize: 12, color: 'var(--text-secondary)', textTransform: 'uppercase', letterSpacing: '0.05em', whiteSpace: 'nowrap' }}>
                    Jefe{(inspectData.jefes?.length ?? 0) > 1 ? 's' : ''} de Recinto
                  </span>
                  {(inspectData.jefes?.length > 0) ? (
                    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 10, marginLeft: 4 }}>
                      {(inspectData.jefes || []).map((jefe: any, idx: number) => (
                        <div key={jefe.id || idx} style={{ display: 'flex', alignItems: 'center', gap: 8, background: 'rgba(46,204,113,0.08)', border: '1px solid rgba(46,204,113,0.2)', borderRadius: 8, padding: '4px 12px' }}>
                          <div className="avatar" style={{ width: 26, height: 26, fontSize: 10 }}>{jefe.nombre?.[0]}{jefe.apellido_paterno?.[0]}</div>
                          <div style={{ display: 'flex', flexDirection: 'column' }}>
                            <span style={{ fontWeight: 700, fontSize: 13, lineHeight: '1.2' }}>{jefe.nombre} {jefe.apellido_paterno} {jefe.apellido_materno}</span>
                            <div style={{ display: 'flex', gap: 6, alignItems: 'center', marginTop: 1 }}>
                              <span style={{ fontSize: 11, color: 'var(--gold)', fontWeight: 800, fontFamily: 'monospace' }}> {jefe.ci || 'S/CI'}</span>
                              {jefe.telefono && <span style={{ fontSize: 11, color: 'var(--text-secondary)' }}>📞 {jefe.telefono}</span>}
                            </div>
                          </div>
                          <span style={{ fontSize: 10, background: 'rgba(46,204,113,0.2)', color: 'var(--green)', padding: '1px 7px', borderRadius: 20, fontWeight: 700 }}>✅</span>
                          <button 
                            className="btn-icon" 
                            style={{ padding: 6, color: 'var(--text-secondary)', marginLeft: 8, background: 'rgba(59,130,246,0.1)', borderRadius: 6 }}
                            onClick={() => openEdit(jefe)}
                            title="Editar Jefe de Recinto"
                          >
                            <Edit2 size={18} />
                          </button>
                          <button 
                            className="btn-icon" 
                            style={{ padding: 6, color: 'var(--red)', background: 'rgba(230,57,70,0.1)', borderRadius: 6, marginLeft: 4 }}
                            onClick={() => handleDelete(jefe)}
                            title="Eliminar Jefe de Recinto"
                          >
                            <Trash2 size={16} />
                          </button>
                        </div>
                      ))}
                    </div>
                   ) : (
                    <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
                      <span style={{ marginLeft: 4, fontSize: 13, color: 'var(--red)', fontWeight: 600 }}>⚠️ Sin jefe de recinto asignado</span>
                      <button 
                        className="btn-icon" 
                        style={{ padding: '4px 8px', color: 'var(--red)', background: 'rgba(230,57,70,0.08)', borderRadius: 6, border: '1px dashed rgba(230,57,70,0.3)', display: 'flex', alignItems: 'center', gap: 5, fontSize: 11, fontWeight: 700 }}
                        onClick={() => openAssign(null, 'titular')}
                        title="Asignar Jefe de Recinto"
                      >
                        <Plus size={16} /> ASIGNAR
                      </button>
                    </div>
                  )}
                </div>
              </div>

              {/* Tabla de Mesas */}
              <div style={{ overflowX: 'auto' }}>
                <table style={{ width: '100%', tableLayout: 'fixed' }}>
                  <thead>
                    <tr style={{ height: 44 }}>
                      <th style={{ width: 70, textAlign: 'center' }}>Mesa</th>
                      <th style={{ width: 100 }}>C.I.</th>
                      <th>Delegado Titular</th>
                      <th style={{ width: 400, textAlign: 'center' }}>Resultados Reportados</th>
                      <th style={{ width: 100, textAlign: 'center' }}>Estado</th>
                    </tr>
                  </thead>
                  <tbody>
                    {inspectData.mesas.length === 0 ? (
                      <tr><td colSpan={4} style={{ padding: 32, textAlign: 'center', color: 'var(--text-secondary)' }}>No hay mesas registradas para este recinto.</td></tr>
                    ) : inspectData.mesas.map(mesa => (
                      <tr key={mesa.id} style={{ height: 60 }}>
                        <td style={{ textAlign: 'center', fontWeight: 800, fontFamily: 'monospace', fontSize: 16, color: 'var(--blue)', position: 'relative' }}>
                          {mesa.resultados?.observacion?.toUpperCase().includes('JEFE') && (
                            <div style={{ position: 'absolute', top: 8, right: 8, width: 8, height: 8, background: '#f59e0b', borderRadius: '50%', border: '2px solid white', boxShadow: '0 0 0 1px #f59e0b' }} title="Reportado por el Jefe de Recinto" />
                          )}
                          {mesa.numero}
                        </td>
                        <td style={{ fontFamily: 'monospace', fontWeight: 800, fontSize: 13, color: 'var(--gold)' }}>
                          {mesa.titular?.ci || '—'}
                        </td>
                        <td>
                          {mesa.titular ? (
                            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                              <div className="avatar" style={{ width: 26, height: 26, fontSize: 10, flexShrink: 0 }}>{mesa.titular.nombre?.[0]}</div>
                              <div>
                                <div style={{ fontWeight: 600, fontSize: 13 }}>{mesa.titular.nombre} {mesa.titular.apellido_paterno} {mesa.titular.apellido_materno}</div>
                                <div style={{ display: 'flex', gap: 6, alignItems: 'center' }}>
                                  <div style={{ fontSize: 9, color: 'var(--gold)', textTransform: 'uppercase', fontWeight: 700 }}>Titular</div>
                                  {mesa.titular.telefono && <div style={{ fontSize: 10, color: 'var(--text-secondary)' }}>📞 {mesa.titular.telefono}</div>}
                                   <button 
                                    className="btn-icon" 
                                    style={{ padding: 6, color: 'var(--text-secondary)', opacity: 0.8, background: 'rgba(59,130,246,0.08)', borderRadius: 4 }}
                                    onClick={() => openEdit(mesa.titular)}
                                    title="Editar Titular"
                                  >
                                    <Edit2 size={18} />
                                  </button>
                                  <button 
                                    className="btn-icon" 
                                    style={{ padding: 6, color: 'var(--red)', background: 'rgba(230,57,70,0.06)', borderRadius: 4, marginLeft: 2 }}
                                    onClick={() => handleDelete(mesa.titular)}
                                    title="Eliminar Titular"
                                  >
                                    <Trash2 size={15} />
                                  </button>
                                </div>
                              </div>
                            </div>
                          ) : (
                            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                              <span style={{ fontSize: 12, color: 'var(--text-secondary)', fontStyle: 'italic' }}>— Sin titular</span>
                                 <button 
                                className="btn-icon" 
                                style={{ padding: '4px 8px', color: 'var(--gold)', background: 'rgba(212,175,55,0.08)', borderRadius: 4, border: '1px dashed rgba(212,175,55,0.3)', display: 'flex', alignItems: 'center', gap: 4, fontSize: 10, fontWeight: 700 }}
                                onClick={() => openAssign(mesa.id, 'titular')}
                                title="Asignar Titular"
                              >
                                <Edit2 size={16} /> ASIGNAR
                              </button>
                            </div>
                          )}
                        </td>
                        <td>
                          {mesa.resultados ? (
                            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6 }}>
                              <div style={{ display: 'flex', gap: 10, justifyContent: 'center', flexWrap: 'nowrap' }}>
                                <span style={{ fontSize: 12, background: 'rgba(59,130,246,0.08)', border: '1px solid rgba(59,130,246,0.2)', color: 'var(--blue)', padding: '6px 12px', borderRadius: 8, fontWeight: 800, whiteSpace: 'nowrap' }} title="JACHAJAKISA">
                                  JACHA: {mesa.resultados.votos_jachajakisa}
                                </span>
                                <span style={{ fontSize: 12, background: 'rgba(230,57,70,0.08)', border: '1px solid rgba(230,57,70,0.2)', color: 'var(--red)', padding: '6px 12px', borderRadius: 8, fontWeight: 800, whiteSpace: 'nowrap' }} title="PATRIA">
                                  PATRIA: {mesa.resultados.votos_patria}
                                </span>
                                <span style={{ fontSize: 12, background: 'var(--bg-secondary)', border: '1px solid var(--border)', color: 'var(--text-secondary)', padding: '6px 12px', borderRadius: 8, fontWeight: 700, whiteSpace: 'nowrap' }} title="Votos Blancos">
                                  BL: {mesa.resultados.votos_blancos}
                                </span>
                                <span style={{ fontSize: 12, background: 'var(--bg-secondary)', border: '1px solid var(--border)', color: 'var(--text-secondary)', padding: '6px 12px', borderRadius: 8, fontWeight: 700, whiteSpace: 'nowrap' }} title="Votos Nulos">
                                  NU: {mesa.resultados.votos_nulos}
                                </span>
                              </div>
                              {mesa.resultados.observacion?.toUpperCase().includes('JEFE') && (
                                <div style={{ fontSize: 10, fontWeight: 800, color: '#92400e', background: '#fef3c7', border: '1px solid #fcd34d', padding: '3px 10px', borderRadius: 6, textTransform: 'uppercase', display: 'inline-flex', alignItems: 'center', gap: 6, letterSpacing: '0.02em', marginTop: 4 }} title="El delegado titular no cumplió su función y el Jefe tuvo que reportar.">
                                  ⚠️ Reportado por el Jefe
                                </div>
                              )}
                            </div>
                          ) : (
                            <div style={{ textAlign: 'center', fontSize: 11, color: 'var(--text-secondary)', fontStyle: 'italic' }}>
                              — Sin acta reportada
                            </div>
                          )}
                        </td>
                        <td style={{ textAlign: 'center' }}>
                          {mesa.estado === 'llena' && <span style={{ fontSize: 11, background: 'rgba(46,204,113,0.15)', color: 'var(--green)', padding: '3px 10px', borderRadius: 20, fontWeight: 700, display: 'inline-block' }}>🟢 Completa</span>}
                          {mesa.estado === 'parcial' && <span style={{ fontSize: 11, background: 'rgba(245,197,24,0.15)', color: 'var(--gold)', padding: '3px 10px', borderRadius: 20, fontWeight: 700, display: 'inline-block' }}>🟡 Parcial</span>}
                          {mesa.estado === 'vacia' && <span style={{ fontSize: 11, background: 'rgba(230,57,70,0.1)', color: 'var(--red)', padding: '3px 10px', borderRadius: 20, fontWeight: 700, display: 'inline-block' }}>🔴 Vacía</span>}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>

              {/* Footer */}
              <div style={{ padding: '12px 20px', borderTop: '1px solid var(--border)', background: 'var(--bg-secondary)', display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <div style={{ fontSize: 12, color: 'var(--text-secondary)' }}>{inspectData.mesas.length} mesas registradas en este recinto</div>
                <div style={{ display: 'flex', gap: 8 }}>
                  <button
                    className="btn btn-outline"
                    style={{ fontSize: 12, color: 'var(--green)', borderColor: 'rgba(46,204,113,0.4)' }}
                    onClick={exportRecintoExcel}
                    title="Descargar Excel de este recinto"
                  >
                    <FileDown size={14} /> Exportar Excel
                  </button>
                  <button className="btn btn-gold" style={{ fontSize: 12 }} onClick={() => {
                    const recintoInfo = (appCache.recintos || []).find((r: any) => r.id === inspectRecintoId)
                    if (recintoInfo?.municipio) setFilterMunicipio(recintoInfo.municipio)
                    setFilterRecinto(inspectRecintoId)
                    closeInspect()
                    setCurrentPage(1)
                  }}><Users size={13} /> Ver militantes de este recinto</button>
                </div>
              </div>
            </div>
          ) : null}
        </div>
      ) : (
        /* ── MODO TABLA DE MILITANTES ── */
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
            <table style={{ tableLayout: 'fixed', width: '100%', minWidth: 850 }}>
              <thead>
                <tr>
                  <th style={{ width: 85 }}>Carnet</th>
                  <th style={{ width: 180 }}>Militante</th>
                  <th style={{ width: 85 }}>C.I.</th>
                  <th style={{ width: 90 }}>Teléfono</th>
                  <th style={{ width: 130 }}>Ubicación</th>
                  <th style={{ width: 180 }}>Recinto / Mesa</th>
                  <th style={{ width: 85, textAlign: 'center' }}>Estado</th>
                  <th style={{ width: 85, textAlign: 'center' }}>Afiliación</th>
                  <th style={{ width: 95, textAlign: 'center' }}>Acciones</th>
                </tr>
              </thead>
              <tbody>
                {militantes.map((m) => (
                  <tr key={m.id}>
                    <td>
                      <div style={{ fontSize: 10, color: 'var(--text-secondary)', opacity: 0.7 }}>JACH-2026</div>
                      <div style={{ fontFamily: 'monospace', fontSize: 13, fontWeight: 800, color: 'var(--gold)', marginTop: -2 }}>
                        {m.numero_carnet?.split('-').pop() || '—'}
                      </div>
                    </td>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 8, overflow: 'hidden' }}>
                        <div className="avatar" style={{ width: 24, height: 24, fontSize: 10, flexShrink: 0 }}>
                          {m.nombre?.[0]}
                        </div>
                        <div style={{ overflow: 'hidden', lineHeight: '1.2' }}>
                          <div style={{ fontWeight: 700, fontSize: 13, textOverflow: 'ellipsis', overflow: 'hidden' }}>
                            {m.nombre}
                          </div>
                          <div style={{ fontSize: 11, color: 'var(--text-secondary)', textOverflow: 'ellipsis', overflow: 'hidden', textTransform: 'uppercase' }}>
                            {m.apellido_paterno} {m.apellido_materno}
                          </div>
                        </div>
                      </div>
                    </td>
                    <td style={{ fontFamily: 'monospace', fontSize: 13 }}>{m.ci}</td>
                    <td style={{ fontSize: 13 }}>{m.telefono || '—'}</td>
                    <td>
                      <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--text-secondary)', textTransform: 'uppercase' }}>
                        {m.provincia_nombre || '—'}
                      </div>
                      <div style={{ fontSize: 12, fontWeight: 800, color: 'var(--blue)' }}>
                        {m.municipio_nombre || '—'}
                      </div>
                    </td>
                    <td>
                      <div style={{ fontWeight: 600, fontSize: 13, display: 'flex', alignItems: 'center', gap: 6 }}>
                        {m.recinto_nombre || 'Sin recinto'}
                        {m.recinto_distrito && (
                          <span style={{ fontSize: 9, background: 'rgba(59,130,246,0.1)', color: 'var(--blue)', padding: '1px 6px', borderRadius: 4, fontWeight: 800 }}>
                            {m.recinto_distrito.replace('DISTRITO', 'D')}
                          </span>
                        )}
                      </div>
                      <div style={{ fontSize: 11, color: 'var(--gold)', display: 'flex', alignItems: 'center', gap: 4, marginTop: 2, textOverflow: 'ellipsis', overflow: 'hidden', whiteSpace: 'nowrap' }}>
                        <MapPin size={10} />
                        {m.mesa_numero ? `Mesa ${m.mesa_numero}` : (m.cargo_interno?.includes('Jefe') || m.cargo_interno?.includes('JEFE') ? 'JEFE DE RECINTO' : 'Sin mesa')}
                        <span style={{ marginLeft: 4, opacity: 0.7 }}>
                          ({m.mesa_id ? ((m.rol_electoral || 'titular').charAt(0).toUpperCase() + (m.rol_electoral || 'titular').slice(1)) : 'Responsable'})
                        </span>
                      </div>
                    </td>
                    <td style={{ textAlign: 'center' }}><span className={estadoBadge(m.estado)} style={{ fontSize: 9 }}>{m.estado}</span></td>
                    <td style={{ fontSize: 11, color: 'var(--text-secondary)', textAlign: 'center' }}>
                      {m.fecha_afiliacion ? new Date(m.fecha_afiliacion).toLocaleDateString('es-BO', { day: '2-digit', month: '2-digit', year: 'numeric' }) : '—'}
                    </td>
                    <td style={{ textAlign: 'center' }}>
                      <div style={{ display: 'flex', gap: 4, justifyContent: 'center' }}>
                        <button
                          className="btn-icon"
                          style={{ padding: '5px', color: 'var(--blue)', background: 'rgba(59,130,246,0.05)', borderRadius: 6 }}
                          title="Ver detalle"
                          onClick={() => openView(m)}
                        >
                          <Eye size={15} />
                        </button>
                        <button
                          className="btn-icon"
                          style={{ padding: '5px', color: 'var(--gold)', background: 'rgba(212,175,55,0.05)', borderRadius: 6 }}
                          title="Editar"
                          onClick={() => openEdit(m)}
                        >
                          <Edit2 size={15} />
                        </button>
                        <button
                          className="btn-icon"
                          style={{ padding: '5px', color: 'var(--red)', background: 'rgba(230,57,70,0.05)', borderRadius: 6 }}
                          title="Eliminar"
                          onClick={() => handleDelete(m)}
                        >
                          <Trash2 size={15} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>

        {/* Paginación */}
        <div style={{ borderTop: '1px solid var(--border)', padding: '12px 16px', display: 'flex', justifyContent: 'space-between', alignItems: 'center', background: 'rgba(255,255,255,0.5)' }}>
          <div style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
            Mostrando <span style={{ fontWeight: 600 }}>{((currentPage - 1) * PAGE_SIZE) + 1}</span> a <span style={{ fontWeight: 600 }}>{Math.min(currentPage * PAGE_SIZE, total)}</span> de <span style={{ fontWeight: 600 }}>{total.toLocaleString()}</span> registros
          </div>
          <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
            <button 
              type="button"
              className="btn btn-outline" 
              style={{ height: 36, padding: '0 16px', fontSize: 13 }}
              disabled={currentPage === 1 || loading}
              onClick={() => setCurrentPage(prev => Math.max(1, prev - 1))}
            >
              Anterior
            </button>
            <div style={{ padding: '0 12px', fontSize: 13, fontWeight: 700, color: 'var(--gold)' }}>
              Página {currentPage} de {Math.max(1, Math.ceil(total / PAGE_SIZE))}
            </div>
            <button 
              type="button"
              className="btn btn-outline" 
              style={{ height: 36, padding: '0 16px', fontSize: 13 }}
              disabled={currentPage * PAGE_SIZE >= total || loading}
              onClick={() => setCurrentPage(prev => prev + 1)}
            >
              Siguiente
            </button>
          </div>
        </div>
      </div>
      )}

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
                { icon: Phone, label: 'Teléfono', value: selected.telefono || '—' },
                {
                  icon: Shield, label: 'Geolocalización Biométrica', value: (() => {
                    const g = selected.geodata_identidad;
                    if (g && g.latitud && g.longitud) {
                      return `GPS: ${g.latitud.toFixed(5)}, ${g.longitud.toFixed(5)}`;
                    }
                    return 'No capturada';
                  })()
                },
                { icon: Shield, label: 'Cargo Interno', value: selected.cargo_interno || '—' },
                { icon: Building2, label: 'Recinto', value: selected.recinto_nombre || 'Sin recinto' },
                { icon: MapPin, label: 'Ubicación', value: `${selected.municipio_nombre || '—'} / ${selected.provincia_nombre || '—'}` },
                { icon: Calendar, label: 'Fecha Afiliación', value: selected.fecha_afiliacion ? new Date(selected.fecha_afiliacion).toLocaleDateString('es-BO') : '—' },
                { icon: MapPin, label: 'Dirección', value: (selected as any).direccion || '—' },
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
                  <input className="input" value={form.nombre || ''} onChange={e => setForm({ ...form, nombre: e.target.value })} required placeholder="Ej: Juan Carlos" />
                </div>
                <div className="form-group">
                  <label className="label">Apellido Paterno *</label>
                  <input className="input" value={form.apellido_paterno || ''} onChange={e => setForm({ ...form, apellido_paterno: e.target.value })} required placeholder="Ej: Mamani" />
                </div>
                <div className="form-group">
                  <label className="label">Apellido Materno</label>
                  <input className="input" value={form.apellido_materno || ''} onChange={e => setForm({ ...form, apellido_materno: e.target.value })} placeholder="Ej: Quispe" />
                </div>
                <div className="form-group">
                  <label className="label">Cédula de Identidad *</label>
                  <input className="input" value={form.ci || ''} onChange={e => setForm({ ...form, ci: e.target.value })} required placeholder="Ej: 12345678 OR" />
                </div>
                <div className="form-group">
                  <label className="label">Teléfono</label>
                  <input className="input" value={form.telefono || ''} onChange={e => setForm({ ...form, telefono: e.target.value })} placeholder="Ej: 70000000" />
                </div>
                <div className="form-group span-2" style={{ position: 'relative' }}>
                  <label className="label">Recinto Electoral (Buscador) *</label>
                  <div style={{ position: 'relative' }}>
                    <Search size={16} style={{ position: 'absolute', left: 12, top: '50%', transform: 'translateY(-50%)', color: 'var(--text-secondary)' }} />
                    <input
                      className="input"
                      style={{ paddingLeft: 38 }}
                      placeholder="Escribe el nombre del recinto o municipio..."
                      value={recintoSearch || ''}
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
                          r.municipio.toLowerCase().includes(recintoSearch.toLowerCase()) ||
                          r.localidad.toLowerCase().includes(recintoSearch.toLowerCase()) ||
                          r.distrito.toLowerCase().includes(recintoSearch.toLowerCase())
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
                            <div style={{ fontSize: 11, color: 'var(--text-secondary)' }}>
                              {r.municipio} {r.municipio === 'Oruro' && r.distrito ? `— ${r.distrito}` : (r.localidad ? `— ${r.localidad}` : '')} — {r.provincia}
                            </div>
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
                      value={form.mesa_id === null && form.cargo_interno === 'Jefe de Recinto' ? 'jefe' : (form.mesa_id || '')} 
                      onChange={e => {
                        if (e.target.value === 'jefe') {
                          setForm({ ...form, mesa_id: null, cargo_interno: 'Jefe de Recinto' })
                        } else {
                          const val = e.target.value ? parseInt(e.target.value) : null
                          setForm({ ...form, mesa_id: val, cargo_interno: val ? form.cargo_interno : '' })
                        }
                      }}
                      required
                    >
                      <option value="">— Selecciona Mesa —</option>
                      <option value="jefe" style={{ fontWeight: 800, color: 'var(--gold)' }}>⭐ JEFE DE RECINTO (General)</option>
                      {mesas.map(m => (
                        <option key={m.id} value={m.id}>
                          Mesa {m.numero} {m.militantes?.[0]?.count > 0 ? `(${m.militantes[0].count} asignados)` : '(Libre)'}
                        </option>
                      ))}
                    </select>
                  </div>
                )}

                {form.recinto_id && form.mesa_id && (
                  <div className="form-group fade-in">
                    <label className="label">Cargo Electoral</label>
                    <select 
                      className="input" 
                      value={form.rol_electoral || 'titular'} 
                      onChange={e => setForm({ ...form, rol_electoral: e.target.value as any })}
                    >
                      <option value="titular">Delegado Titular</option>
                      <option value="suplente">Delegado Suplente</option>
                    </select>
                  </div>
                )}
                <div className="form-group">
                  <label className="label">Estado</label>
                  <select className="input" value={form.estado} onChange={e => setForm({ ...form, estado: e.target.value })}>
                    {ESTADOS.map(s => <option key={s} value={s}>{s.charAt(0).toUpperCase() + s.slice(1)}</option>)}
                  </select>
                </div>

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
