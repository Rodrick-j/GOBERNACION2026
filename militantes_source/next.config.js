/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  output: 'export', // Optimized for Cloudflare Pages (Static Export)
  images: {
    unoptimized: true, // Required for 'output: export'
    domains: ['zwqvezcdjardoiuuypds.supabase.co', 'firebasestorage.googleapis.com'],
  },
  productionBrowserSourceMaps: false, // Ocultar código en pestaña Sources
  compiler: {
    removeConsole: process.env.NODE_ENV === 'production', // Eliminar logs en producción
  },
  swcMinify: true,
  experimental: {
    optimizePackageImports: ['lucide-react', 'signature_pad'],
  },
}

module.exports = nextConfig
