import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactStrictMode: false,
  allowedDevOrigins: ["192.168.0.13"],
  output: 'export',
  images: {
    unoptimized: true,
  },
  productionBrowserSourceMaps: false, // Oculta el código fuente original en el navegador
  compiler: {
    removeConsole: process.env.NODE_ENV === 'production', // Elimina console.log en producción
  },
  typescript: {
    ignoreBuildErrors: true,
  },
  eslint: {
    ignoreDuringBuilds: true,
  },
  experimental: {
    optimizePackageImports: ['lucide-react', 'recharts', 'leaflet', 'date-fns', 'xlsx'],
  },
} as any;

export default nextConfig;
