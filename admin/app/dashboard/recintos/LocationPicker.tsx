'use client'
import { useEffect } from 'react'
import { 
  MapContainer, 
  TileLayer, 
  Marker, 
  useMapEvents, 
  useMap,
  LayersControl,
  Circle
} from 'react-leaflet'
import L from 'leaflet'
import { Search, Map as MapIcon, Globe, Navigation2 } from 'lucide-react'
import { useState } from 'react'

const { BaseLayer } = LayersControl
import 'leaflet/dist/leaflet.css'

// Fix Leaflet icons
if (typeof window !== 'undefined') {
  // @ts-ignore
  delete L.Icon.Default.prototype._getIconUrl;
  L.Icon.Default.mergeOptions({
    iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
    iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
    shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
  });
}

function MapEvents({ onClick }: { onClick: (lat: number, lon: number) => void }) {
  useMapEvents({
    click(e) {
      onClick(e.latlng.lat, e.latlng.lng)
    },
  })
  return null
}

function RecenterMap({ lat, lon }: { lat: number, lon: number }) {
  const map = useMap()
  useEffect(() => {
    if (lat && lon) {
      // Usamos zoom 18 para que se vea el detalle del recinto automáticamente
      map.setView([lat, lon], 18)
    }
  }, [lat, lon, map])
  return null
}

function LocationMarker({ lat, lon, onChange }: { lat: number | null, lon: number | null, onChange?: (lat: number, lon: number) => void }) {
  useMapEvents({
    click(e) {
      if (onChange) onChange(e.latlng.lat, e.latlng.lng)
    },
  })

  return lat !== null && lon !== null ? (
    <>
      <Marker position={[lat, lon]} />
      <Circle 
        center={[lat, lon]} 
        radius={500} 
        pathOptions={{ fillColor: 'var(--gold)', fillOpacity: 0.1, color: 'var(--gold)', weight: 1, dashArray: '5, 5' }} 
      />
    </>
  ) : null
}

function GeocodeSearch({ onSelect }: { onSelect: (lat: number, lon: number) => void }) {
  const [query, setQuery] = useState('')
  const [loading, setLoading] = useState(false)
  const map = useMap()

  const handleSearch = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!query) return
    setLoading(false)
    try {
      setLoading(true)
      const res = await fetch(`https://nominatim.openstreetmap.org/search?format=json&q=${encodeURIComponent(query + ', Oruro, Bolivia')}`)
      const data = await res.json()
      if (data && data.length > 0) {
        const { lat, lon } = data[0]
        const nLat = parseFloat(lat)
        const nLon = parseFloat(lon)
        onSelect(nLat, nLon)
        map.setView([nLat, nLon], 16)
      } else {
        alert('No se encontró la ubicación')
      }
    } catch (err) {
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div style={{ position: 'absolute', top: 10, left: 50, zIndex: 1000, display: 'flex', gap: 4 }}>
      <div style={{ display: 'flex', background: 'var(--bg-primary)', borderRadius: 20, padding: '2px 10px', border: '1px solid var(--border)', boxShadow: '0 4px 12px rgba(0,0,0,0.3)', alignItems: 'center' }}>
        <Search size={14} style={{ color: 'var(--text-secondary)', marginRight: 6 }} />
        <input 
          type="text" 
          value={query}
          onChange={e => setQuery(e.target.value)}
          onKeyDown={e => {
            if (e.key === 'Enter') handleSearch(e as any)
          }}
          placeholder="Buscar lugar o calle..." 
          style={{ background: 'none', border: 'none', color: 'var(--text-primary)', fontSize: 12, padding: '6px 0', width: 140, outline: 'none' }}
        />
        <button type="button" onClick={handleSearch} disabled={loading} style={{ background: 'none', border: 'none', color: 'var(--gold)', cursor: 'pointer', padding: 4 }}>
          {loading ? '...' : <Navigation2 size={14} />}
        </button>
      </div>
    </div>
  )
}

export default function LocationPicker({ lat, lon, onChange }: { 
  lat: number | null, 
  lon: number | null, 
  onChange?: (lat: number, lon: number) => void 
}) {
  const center: [number, number] = lat && lon ? [lat, lon] : [-17.9647, -67.1102] // Oruro default

  return (
    <div style={{ position: 'relative', height: '100%', width: '100%' }}>
      <MapContainer 
        center={center} 
        zoom={13} 
        style={{ height: '100%', width: '100%' }}
        zoomControl={true}
      >
        <LayersControl position="topright">
          <BaseLayer checked name="Mapa de Calles">
            <TileLayer 
              attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
              url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" 
            />
          </BaseLayer>
          <BaseLayer name="Vista Satelital">
            <TileLayer
              attribution='&copy; ESRI World Imagery'
              url="https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}"
            />
          </BaseLayer>
        </LayersControl>

        <LocationMarker lat={lat} lon={lon} onChange={onChange} />
        <RecenterMap lat={lat || 0} lon={lon || 0} />
        {onChange && <GeocodeSearch onSelect={onChange} />}
      </MapContainer>
    </div>
  )
}
