'use client'
import { Lock } from 'lucide-react'
export default function AuditoriaPage() {
  return (
    <div>
      <div style={{ marginBottom:24 }}>
        <h1 style={{ fontSize:22, fontWeight:800, marginBottom:6 }}>
          <Lock size={22} style={{ display:'inline', verticalAlign:'middle', marginRight:8 }} />
          Log de Auditoría
        </h1>
        <p style={{ fontSize:14, color:'var(--text-secondary)' }}>Trazabilidad completa de todas las acciones críticas del sistema</p>
      </div>
      <div className="card" style={{ textAlign:'center', padding:60 }}>
        <Lock size={48} color="var(--gold)" style={{ marginBottom:16, opacity:0.5 }} />
        <p style={{ color:'var(--text-secondary)' }}>Módulo de auditoría — disponible para rol Auditor y Superadmin</p>
      </div>
    </div>
  )
}
