'use client'

import { useState } from 'react'
import { FileText as FileIcon, Download as DownloadIcon, Loader2 as LoaderIcon } from 'lucide-react'
import { supabase } from '@/lib/supabase'

export default function ReportesPage() {
  const [loading, setLoading] = useState<string | null>(null)

  const downloadCSV = (data: any[], filename: string) => {
    if (data.length === 0) return alert('No hay datos para exportar')
    
    const headers = Object.keys(data[0]).join(',')
    const rows = data.map(obj => 
      Object.values(obj).map(val => {
        const str = String(val ?? '');
        return `"${str.replace(/"/g, '""')}"`;
      }).join(',')
    )
    const csvContent = "\ufeff" + [headers, ...rows].join('\n')
    
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' })
    const link = document.createElement('a')
    const url = URL.createObjectURL(blob)
    link.setAttribute('href', url)
    link.setAttribute('download', `${filename}_${new Date().toISOString().split('T')[0]}.csv`)
    link.style.visibility = 'hidden'
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
  }

  const handleDownload = async (reportId: string) => {
    setLoading(reportId)
    try {
      if (reportId === 'padron') {
        const { data } = await supabase.from('militantes').select('numero_carnet, nombre, apellido_paterno, apellido_materno, ci, telefono, recintos(nombre), mesas(numero)')
        const formatted = (data || []).map((m: any) => ({
          CARNET: m.numero_carnet,
          NOMBRE: m.nombre,
          APELLIDOS: `${m.apellido_paterno} ${m.apellido_materno || ''}`,
          CI: m.ci,
          TELEFONO: m.telefono || '',
          RECINTO: (m.recintos as any)?.nombre || '—',
          MESA: (m.mesas as any)?.numero || '—'
        }))
        downloadCSV(formatted, 'padron_militantes')
      } 
      
      else if (reportId === 'jefes') {
        const { data } = await supabase
          .from('militantes')
          .select('nombre, apellido_paterno, telefono, recintos(nombre, distrito, circunscripcion, zonas(municipios(nombre)))')
          .ilike('cargo_interno', '%Jefe%')
        
        const formatted = (data || []).map((m: any) => ({
          MUNICIPIO: (m.recintos as any)?.zonas?.municipios?.nombre || '—',
          DISTRITO: (m.recintos as any)?.distrito || '—',
          CIRC: (m.recintos as any)?.distrito || '—',
          RECINTO: (m.recintos as any)?.nombre || '—',
          JEFE_RECINTO: `${m.nombre} ${m.apellido_paterno}`,
          TELEFONO: m.telefono || '—'
        }))
        downloadCSV(formatted, 'jefes_de_recinto')
      }

      else if (reportId === 'delegados_distrito') {
        // Query complejo: Militantes en Oruro Distritos 1-5
        const { data } = await supabase
          .from('militantes')
          .select('nombre, apellido_paterno, telefono, cargo_interno, mesa_id, mesas(numero), recintos!inner(nombre, distrito, zonas(municipios(nombre)))')
          .eq('recintos.zonas.municipios.nombre', 'Oruro')
        
        // Filtramos distritos 1-5 en JS para ser más precisos
        const distritosPermitidos = ['DISTRITO 1','DISTRITO 2','DISTRITO 3','DISTRITO 4','DISTRITO 5'];
        const filtered = (data || []).filter((m: any) => 
          distritosPermitidos.some(d => m.recintos?.distrito?.toUpperCase().includes(d))
        ).sort((a: any, b: any) => (a.recintos?.distrito || '').localeCompare(b.recintos?.distrito || ''));

        const formatted = filtered.map((m: any) => {
          let rol = 'SIN ASIGNAR';
          if (m.cargo_interno?.toUpperCase().includes('JEFE')) rol = 'JEFE DE RECINTO';
          else if (m.mesa_id) rol = `DELEGADO DE MESA ${m.mesas?.numero || ''}`;

          return {
            DISTRITO: m.recintos?.distrito || '—',
            RECINTO: m.recintos?.nombre || '—',
            ROL: rol,
            MESA: m.mesas?.numero || '—',
            NOMBRE_COMPLETO: `${m.nombre} ${m.apellido_paterno}`.toUpperCase(),
            TELEFONO: m.telefono || '—'
          }
        });

        downloadCSV(formatted, 'delegados_y_jefes_por_distrito_capital')
      }

      else if (reportId === 'resultados') {
        const { data } = await supabase.from('resultados_mesa').select('votos_jach, votos_patria, votos_blanco, votos_nulo, mesas(recinto_id, recintos(zonas(municipios(nombre))))')
        const munis: Record<string, any> = {}
        data?.forEach((r: any) => {
          const mName = (r.mesas as any)?.recintos?.zonas?.municipios?.nombre || 'Sin Municipio'
          if (!munis[mName]) munis[mName] = { MUNICIPIO: mName, JACHAJAKISA: 0, PATRIA: 0, BLANCOS: 0, NULOS: 0 }
          munis[mName].JACHAJAKISA += r.votos_jach
          munis[mName].PATRIA += r.votos_patria
          munis[mName].BLANCOS += r.votos_blanco
          munis[mName].NULOS += r.votos_nulo
        })
        downloadCSV(Object.values(munis), 'resultados_por_municipio')
      }

      else if (reportId === 'auditoria') {
        const { data } = await supabase.from('auditoria_log').select('*').order('created_at', { ascending: false }).limit(2000)
        downloadCSV(data || [], 'log_auditoria')
      }

      else if (reportId === 'cobertura') {
        const { data } = await supabase.from('recintos').select('nombre, mesas(id, resultados_mesa(id))')
        const formatted = (data || []).map((r: any) => ({
          RECINTO: r.nombre,
          TOTAL_MESAS: (r.mesas as any[]).length,
          MESAS_REPORTADAS: (r.mesas as any[]).filter((m: any) => m.resultados_mesa?.length > 0).length,
          PORCENTAJE: (r.mesas as any[]).length > 0 
            ? `${((r.mesas as any[]).filter((m: any) => m.resultados_mesa?.length > 0).length / (r.mesas as any[]).length * 100).toFixed(1)}%`
            : '0%'
        }))
        downloadCSV(formatted, 'cobertura_de_mesas')
      }
    } catch (err) {
      console.error(err)
      alert('Error al generar el reporte')
    } finally {
      setLoading(null)
    }
  }

  const reports = [
    { id: 'delegados_distrito', title: 'Delegados y Jefes (Capital)', desc: 'Estructura por Distritos 1-5 (Sin CI)', type: 'Excel', special: true },
    { id: 'jefes', title: 'Jefes de Recinto (Full)', desc: 'Lista de todos los colegios con responsables', type: 'Excel' },
    { id: 'padron', title: 'Padrón de Militantes', desc: 'Lista completa con datos y carnets', type: 'Excel' },
    { id: 'resultados', title: 'Resultados por Municipio', desc: 'Votos JACHAJAKISA vs PATRIA-ORURO', type: 'Excel' },
    { id: 'cobertura', title: 'Cobertura de Mesas', desc: 'Estado de reporte por recinto', type: 'Excel' },
    { id: 'auditoria', title: 'Log de Auditoría', desc: 'Registro completo de acciones críticas', type: 'Excel' },
    { title: 'Resumen Ejecutivo', desc: 'Dashboard para impresión (PDF)', type: 'PDF', disabled: true },
    { title: 'Actas Digitalizadas', desc: 'Compreso de todas las actas (ZIP)', type: 'ZIP', disabled: true },
  ]

  return (
    <div>
      <div style={{ marginBottom: 24 }}>
        <h1 style={{ fontSize: 22, fontWeight: 800, marginBottom: 6 }}>
          <FileIcon size={22} style={{ display: 'inline', verticalAlign: 'middle', marginRight: 8 }} />
          Reportes y Exportación
        </h1>
        <p style={{ fontSize: 14, color: 'var(--text-secondary)' }}>Genera reportes de alta calidad para coordinación territorial</p>
      </div>
      
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: 16 }}>
        {reports.map(r => (
          <div 
            key={r.id || r.title} 
            className="card" 
            style={{ 
              border: r.special ? '2px solid var(--gold)' : '1px solid var(--border)',
              opacity: r.disabled ? 0.6 : 1,
              transition: 'transform 0.2s',
              background: r.special ? 'linear-gradient(to bottom right, #fff, #fff9e6)' : 'white'
            }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 12 }}>
              <FileIcon size={20} color={r.special ? 'var(--gold)' : 'var(--blue)'} />
              <span className={`badge ${r.type === 'Excel' ? 'badge-green' : r.type === 'PDF' ? 'badge-red' : 'badge-blue'}`}>
                {r.type}
              </span>
            </div>
            <div style={{ fontWeight: 700, marginBottom: 6, fontSize: 15, color: r.special ? '#856404' : 'inherit' }}>{r.title}</div>
            <div style={{ fontSize: 13, color: 'var(--text-secondary)', marginBottom: 16, minHeight: 40 }}>{r.desc}</div>
            
            <button 
              className={`btn ${r.special ? 'btn-gold' : 'btn-outline'}`}
              style={{ width: '100%', justifyContent: 'center', fontSize: 13 }}
              onClick={() => r.id && handleDownload(r.id)}
              disabled={!!loading || r.disabled}
            >
              {loading === r.id ? (
                <LoaderIcon size={14} className="animate-spin" />
              ) : (
                <DownloadIcon size={14} />
              )}
              {loading === r.id ? 'Generando...' : 'Descargar'}
            </button>
          </div>
        ))}
      </div>
    </div>
  )
}
