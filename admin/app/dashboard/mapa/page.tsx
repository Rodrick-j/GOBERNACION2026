'use client'
import { useEffect, useState, useMemo } from 'react'
import dynamic from 'next/dynamic'
import { supabase } from '@/lib/supabase'
import { Map as MapIcon, Loader2 } from 'lucide-react'
import 'leaflet/dist/leaflet.css'

// Dynamic import of Map components (Leaflet uses window)
const MapContainer = dynamic(() => import('react-leaflet').then(m => m.MapContainer), { ssr: false })
const TileLayer = dynamic(() => import('react-leaflet').then(m => m.TileLayer), { ssr: false })
const Marker = dynamic(() => import('react-leaflet').then(m => m.Marker), { ssr: false })
const Popup = dynamic(() => import('react-leaflet').then(m => m.Popup), { ssr: false })

// 1. Configuración de iconos de Leaflet
let L: any;
if (typeof window !== 'undefined') {
  L = require('leaflet');
  delete L.Icon.Default.prototype._getIconUrl;
  L.Icon.Default.mergeOptions({
    iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
    iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
    shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
  });
}

type RecintoData = {
  recinto_id: number
  recinto: string
  lat: number | null
  lon: number | null
  municipio: string
  provincia: string
  total_mesas: number
  mesas_reportadas: number
  total_jachajakisa: number
  total_patria: number
  total_votos: number
  tendencia: string
}

// 2. Caché Persistente Fuera del Componente (Instant navigation)
let CACHE_MAPA: RecintoData[] | null = null;

// 3. Generador de Iconos Optimizado (Memoizado)
const getIcon = (tendencia: string) => {
  if (typeof window === 'undefined' || !L) return null;
  const color = 
    tendencia === 'JACHAJAKISA' ? '#dc2626' : 
    tendencia === 'PATRIA-ORURO' ? '#f97316' : 
    tendencia === 'EMPATE' ? '#3498db' : '#95a5a6';
  
  return L.divIcon({
    className: 'custom-marker',
    html: `<div style="background-color: ${color}; width: 12px; height: 12px; border-radius: 50%; border: 2px solid white; box-shadow: 0 0 5px rgba(0,0,0,0.3);"></div>`,
    iconSize: [12, 12],
    iconAnchor: [6, 6]
  });
};

// 4. Componente de Marcador con Memo (Evita lag al mover el mapa)
const MemoizedMarker = ({ r }: { r: RecintoData }) => {
  const icon = useMemo(() => getIcon(r.tendencia), [r.tendencia]);
  
  return (
    <Marker position={[r.lat!, r.lon!]} icon={icon}>
      <Popup>
        <div style={{ minWidth: 180, padding: 2 }}>
          <div style={{ fontWeight: 800, fontSize: 12, marginBottom: 2 }}>{r.recinto}</div>
          <div style={{ fontSize: 10, color: '#666', marginBottom: 6 }}>{r.municipio}</div>
          
          <div style={{ display: 'grid', gridTemplateColumns: '1fr auto', gap: 2, fontSize: 11 }}>
            <span style={{ color: '#dc2626', fontWeight: 700 }}>JACHA:</span> <strong>{r.total_jachajakisa}</strong>
            <span style={{ color: '#f97316', fontWeight: 700 }}>PATRIA:</span> <strong>{r.total_patria}</strong>
          </div>
          
          <div style={{ borderTop: '1px solid #eee', marginTop: 8, paddingTop: 4, fontSize: 10 }}>
             Participación: {r.mesas_reportadas}/{r.total_mesas} mesas.
          </div>
        </div>
      </Popup>
    </Marker>
  );
};

export default function MapaPage() {
  const [data, setData] = useState<RecintoData[]>(CACHE_MAPA || [])
  const [loading, setLoading] = useState(!CACHE_MAPA)
  const [filterProvincia, setFilterProvincia] = useState('')
  const [mounted, setMounted] = useState(false)

  useEffect(() => {
    setMounted(true)
    const fetchData = async () => {
      const { data: rows } = await supabase
        .from('stats_recintos')
        .select(`
            *,
            recinto:recinto_id (
              nombre, 
              lat, 
              lon,
              zonas (
                municipios (
                  nombre,
                  provincias (nombre)
                )
              )
            )
        `)
      
      if (rows) {
        const mapped = rows.map((r: any) => ({
          recinto_id: r.recinto_id,
          recinto: r.recinto?.nombre || 'S/N',
          lat: r.recinto?.lat,
          lon: r.recinto?.lon,
          municipio: r.recinto?.zonas?.municipios?.nombre || 'S/M',
          provincia: r.recinto?.zonas?.municipios?.provincias?.nombre || 'S/P',
          total_mesas: r.total_mesas,
          mesas_reportadas: r.mesas_reportadas,
          total_jachajakisa: r.votos_jachajakisa,
          total_patria: r.votos_patria,
          total_votos: r.total_votos,
          tendencia: r.tendencia
        }));
        setData(mapped)
        CACHE_MAPA = mapped
      }
      setLoading(false)
    }
    fetchData()
  }, [])

  const provincias = useMemo(() => Array.from(new Set(data.map(d => d.provincia))).sort(), [data])

  const filtered = useMemo(() => {
    return data.filter(d => {
      if (!d.lat || !d.lon) return false
      if (filterProvincia && d.provincia !== filterProvincia) return false
      return true
    })
  }, [data, filterProvincia])

  if (!mounted) return <div style={{ padding: 40 }}><Loader2 className="animate-spin" /></div>

  return (
    <div style={{ height: 'calc(100dvh - 140px)', display: 'flex', flexDirection: 'column' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
        <div>
          <h1 style={{ fontSize: 22, fontWeight: 800, marginBottom: 4 }}>
            <MapIcon size={22} style={{ display:'inline', verticalAlign:'middle', marginRight: 8 }} />
            Mapa Electoral en Vivo
          </h1>
          <p style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
            Mostrando {filtered.length} recintos activos.
          </p>
        </div>
        
        <div style={{ display: 'flex', gap: 12 }}>
          <select 
            className="input" 
            style={{ width: 180, height: 36, fontSize: 12 }} 
            value={filterProvincia} 
            onChange={e => setFilterProvincia(e.target.value)}
          >
            <option value="">Todas las provincias</option>
            {provincias.map(p => <option key={p} value={p}>{p}</option>)}
          </select>
        </div>
      </div>

      <div style={{ flex: 1, borderRadius: 12, overflow: 'hidden', border: '1px solid var(--border)', position: 'relative' }}>
        {loading ? (
          <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'rgba(255,255,255,0.05)', zIndex: 1000 }}>
            <Loader2 className="animate-spin" color="var(--gold)" />
          </div>
        ) : (
          <MapContainer 
            center={[-18.5, -67.5]} 
            zoom={8} 
            zoomSnap={0.5}
            wheelPxPerZoomLevel={60}
            style={{ height: '100%', width: '100%', background: '#f8f9fa' }}
          >
            <TileLayer
                attribution='&copy; CARTO'
                url="https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png"
            />
            {filtered.map(r => (
              <MemoizedMarker key={r.recinto_id} r={r} />
            ))}
          </MapContainer>
        )}
        
        {/* Leyenda minimalista */}
        <div className="map-legend">
          <div style={{ fontWeight: 700, marginBottom: 6, textTransform: 'uppercase' }}>Referencias</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
              <div style={{ width: 8, height: 8, borderRadius: '50%', background: '#dc2626' }} />
              <span>JACHAJAKISA ganando</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
              <div style={{ width: 8, height: 8, borderRadius: '50%', background: '#f97316' }} />
              <span>PATRIA-ORURO ganando</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
              <div style={{ width: 8, height: 8, borderRadius: '50%', background: '#3498db' }} />
              <span>Empate de votos</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}
