'use client'
import { FileText, Download } from 'lucide-react'
export default function ReportesPage() {
  return (
    <div>
      <div style={{ marginBottom:24 }}>
        <h1 style={{ fontSize:22, fontWeight:800, marginBottom:6 }}>
          <FileText size={22} style={{ display:'inline', verticalAlign:'middle', marginRight:8 }} />
          Reportes y Exportación
        </h1>
        <p style={{ fontSize:14, color:'var(--text-secondary)' }}>Genera reportes en Excel y PDF del sistema electoral</p>
      </div>
      <div style={{ display:'grid', gridTemplateColumns:'repeat(3,1fr)', gap:16 }}>
        {[
          { title:'Padrón de Militantes', desc:'Lista completa con datos y carnets', type:'Excel' },
          { title:'Resultados por Municipio', desc:'Votos JACHAJAKISA vs PATRIA-ORURO', type:'Excel' },
          { title:'Resumen Ejecutivo', desc:'Dashboard comprimido para impresión', type:'PDF' },
          { title:'Log de Auditoría', desc:'Registro completo de acciones críticas', type:'Excel' },
          { title:'Cobertura de Mesas', desc:'Estado de reporte por recinto', type:'Excel' },
          { title:'Actas Digitalizadas', desc:'Archivo comprimido de todas las actas', type:'ZIP' },
        ].map(r => (
          <div key={r.title} className="card" style={{ cursor:'pointer' }}>
            <div style={{ display:'flex', justifyContent:'space-between', alignItems:'flex-start', marginBottom:12 }}>
              <FileText size={20} color="var(--gold)" />
              <span className={`badge ${r.type==='Excel'?'badge-green':r.type==='PDF'?'badge-red':'badge-blue'}`}>
                {r.type}
              </span>
            </div>
            <div style={{ fontWeight:700, marginBottom:6 }}>{r.title}</div>
            <div style={{ fontSize:13, color:'var(--text-secondary)', marginBottom:16 }}>{r.desc}</div>
            <button className="btn btn-outline" style={{ width:'100%', justifyContent:'center',fontSize:13 }}>
              <Download size={14} /> Descargar
            </button>
          </div>
        ))}
      </div>
    </div>
  )
}
