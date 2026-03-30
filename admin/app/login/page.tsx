'use client'
import { useState } from 'react'
import { supabase } from '@/lib/supabase'
import { Shield, Eye, EyeOff, Loader2, Phone, Lock } from 'lucide-react'
import Image from 'next/image'

export default function LoginPage() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPass, setShowPass] = useState(false)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault()
    setLoading(true)
    setError('')
    
    // Transformar teléfono de 8 dígitos a email interno
    let loginEmail = email.trim()
    if (/^\d{8}$/.test(loginEmail)) {
      loginEmail = `${loginEmail}@jacha.bo`
    }

    const { error } = await supabase.auth.signInWithPassword({ 
      email: loginEmail, 
      password 
    })

    if (error) {
      setError('Credenciales incorrectas. Verifica tus datos e intenta de nuevo.')
      setLoading(false)
    } else {
      window.location.href = '/dashboard'
    }
  }

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      background: 'radial-gradient(circle at center, #d00000 0%, #800000 70%, #4a0000 100%)',
      padding: '24px',
      position: 'relative',
      overflow: 'hidden'
    }}>
      {/* Luces de fondo (Sun rays effect) */}
      <div style={{
        position: 'absolute', inset: 0,
        background: 'repeating-conic-gradient(from 0deg, rgba(255,255,255,0.03) 0deg 10deg, transparent 10deg 20deg)',
        pointerEvents: 'none',
      }} />

      <div style={{ width: '100%', maxWidth: '440px', position: 'relative' }} className="fade-in">
        
        {/* Card Principal */}
        <div style={{ 
          background: '#ffffff', 
          borderRadius: '24px', 
          padding: '40px',
          boxShadow: '0 25px 50px -12px rgba(0, 0, 0, 0.5)',
          border: '1px solid rgba(255,255,255,0.1)',
          position: 'relative'
        }}>
          {/* Logo Superior */}
          <div style={{ textAlign: 'center', marginBottom: '32px' }}>
            <div style={{ 
              position: 'relative', 
              width: '220px', 
              height: '180px', 
              margin: '0 auto',
            }}>
              <img 
                src="/logo-jachajakisa.png" 
                alt="JACHA JAKISA Logo" 
                style={{ width: '100%', height: '100%', objectFit: 'contain' }}
              />
            </div>
            <div style={{ 
                height: 4, 
                width: 60, 
                background: '#f5c518', 
                margin: '16px auto', 
                borderRadius: 2 
            }} />
            <h2 style={{ fontSize: 18, fontWeight: 800, color: '#1a1a1a', letterSpacing: '0.5px' }}>
              GESTIÓN ELECTORAL
            </h2>
          </div>

          {error && (
            <div style={{
              background: 'rgba(230,57,70,0.05)', 
              border: '1px solid rgba(230,57,70,0.2)',
              borderRadius: 12, 
              padding: '14px', 
              marginBottom: 24,
              fontSize: 13, 
              color: '#e63946',
              display: 'flex',
              alignItems: 'center',
              gap: 10
            }}>
              <Shield size={16} />
              {error}
            </div>
          )}

          <form onSubmit={handleLogin}>
            <div className="form-group" style={{ marginBottom: 20 }}>
              <label className="label" style={{ color: '#4a5568', fontWeight: 600, fontSize: 12, marginBottom: 8, display: 'block' }}>
                USUARIO (TELÉFONO O EMAIL)
              </label>
              <div style={{ position: 'relative' }}>
                <Phone size={16} style={{ position: 'absolute', left: 14, top: '50%', transform: 'translateY(-50%)', color: '#a0aec0' }} />
                <input
                  className="input"
                  placeholder="Ej: 70000000 o correo"
                  value={email}
                  onChange={e => setEmail(e.target.value)}
                  required
                  style={{ 
                    paddingLeft: 42, 
                    height: 48, 
                    background: '#f7fafc',
                    border: '1px solid #e2e8f0',
                    fontSize: 14,
                    color: '#1a1a1a'
                  }}
                />
              </div>
            </div>

            <div className="form-group" style={{ marginBottom: 32 }}>
              <label className="label" style={{ color: '#4a5568', fontWeight: 600, fontSize: 12, marginBottom: 8, display: 'block' }}>
                CONTRASEÑA
              </label>
              <div style={{ position: 'relative' }}>
                <Lock size={16} style={{ position: 'absolute', left: 14, top: '50%', transform: 'translateY(-50%)', color: '#a0aec0' }} />
                <input
                  className="input"
                  type={showPass ? 'text' : 'password'}
                  placeholder="••••••••"
                  value={password}
                  onChange={e => setPassword(e.target.value)}
                  required
                  style={{ 
                    paddingLeft: 42, 
                    paddingRight: 44, 
                    height: 48, 
                    background: '#f7fafc',
                    border: '1px solid #e2e8f0',
                    fontSize: 14,
                    color: '#1a1a1a'
                  }}
                />
                <button
                  type="button"
                  onClick={() => setShowPass(!showPass)}
                  style={{
                    position: 'absolute', right: 12, top: '50%', transform: 'translateY(-50%)',
                    background: 'none', border: 'none', cursor: 'pointer', color: '#a0aec0',
                  }}
                >
                  {showPass ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </div>
            </div>

            <button
              type="submit"
              className="btn"
              disabled={loading}
              style={{ 
                width: '100%', 
                height: 52,
                justifyContent: 'center', 
                background: 'linear-gradient(135deg, #f5c518 0%, #e6a800 100%)',
                color: '#fff',
                fontSize: 15,
                fontWeight: 700,
                borderRadius: 14,
                boxShadow: '0 10px 20px -5px rgba(245,197,24,0.4)',
                border: 'none',
                cursor: 'pointer',
                transition: 'all 0.2s ease',
                display: 'flex',
                alignItems: 'center',
                gap: 12
              }}
            >
              {loading ? <Loader2 size={20} className="animate-spin" /> : <Shield size={20} />}
              {loading ? 'AUTENTICANDO...' : 'INGRESAR AL PANEL'}
            </button>
          </form>
        </div>

        <div style={{ textAlign: 'center', marginTop: 32 }}>
          <p style={{ fontSize: 13, color: 'rgba(255,255,255,0.7)', fontWeight: 500 }}>
            © 2026 GOBERNACIÓN DE ORURO
          </p>
          <p style={{ fontSize: 11, color: 'rgba(255,255,255,0.4)', marginTop: 4, letterSpacing: 1 }}>
            SISTEMA DE MONITOREO DE ALTA SEGURIDAD
          </p>
        </div>
      </div>
    </div>
  )
}
