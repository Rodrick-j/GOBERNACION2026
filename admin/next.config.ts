import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactStrictMode: false,
  allowedDevOrigins: ["192.168.0.13"],
  output: 'export',
  images: {
    unoptimized: true,
  },
} as any;

export default nextConfig;
