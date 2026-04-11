import type { Metadata, Viewport } from "next";
import { Inter } from "next/font/google";
import "./globals.css";
import Providers from "./Providers";
import Script from "next/script";

const inter = Inter({ subsets: ["latin"] });

export const viewport: Viewport = {
  themeColor: "#dc2626",
  width: "device-width",
  initialScale: 1,
  maximumScale: 1,
  userScalable: false,
};

export const metadata: Metadata = {
  title: "JACHAJAKISA — Sistema Electoral 2026",
  description: "Panel de control electoral y registro de militantes",
  manifest: "/manifest.json",
  appleWebApp: {
    capable: true,
    statusBarStyle: "default",
    title: "JACHAJAKISA",
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="es" suppressHydrationWarning>
      <head>
        <Script 
          id="error-suppression"
          strategy="beforeInteractive"
          dangerouslySetInnerHTML={{
            __html: `
              window.addEventListener('unhandledrejection', (event) => {
                if (event.reason?.message?.includes('MetaMask') || event.reason?.message?.includes('extension')) {
                  event.preventDefault();
                }
              });
              window.onerror = function(message, source, lineno, colno, error) {
                if (message.includes('MetaMask') || message.includes('extension') || (source && source.includes('extension'))) {
                  return true; 
                }
              };
            `
          }} 
        />
      </head>
      <body className={inter.className} suppressHydrationWarning>
        <style dangerouslySetInnerHTML={{ __html: `
          :root {
            --bg-primary: #f1f5f9 !important;
            --border: #cbd5e1 !important;
            --text-primary: #020617 !important;
            --text-secondary: #334155 !important;
            --gold: #f5c518 !important;
            --red: #dc2626 !important;
          }
          .sidebar { background: #0f172a !important; color: #ffffff !important; border-right: 1px solid #1e293b !important; }
          .nav-item { color: #94a3b8 !important; }
          .nav-item:hover { background: rgba(255,255,255,0.05) !important; color: #ffffff !important; }
          .nav-item.active { background: linear-gradient(135deg, #dc2626 0%, #991b1b 100%) !important; color: #ffffff !important; }
          .nav-item.active svg { color: #f5c518 !important; }
          .nav-section { color: #64748b !important; font-weight: 800 !important; }
          .topbar { background: #ffffff !important; border-bottom: 2px solid #cbd5e1 !important; }
          .card { border: 2px solid #cbd5e1 !important; box-shadow: 0 4px 12px rgba(0,0,0,0.05) !important; }
          th { color: #1e293b !important; font-weight: 800 !important; border-bottom: 2px solid #cbd5e1 !important; }
          td { color: #020617 !important; border-bottom: 1px solid #e2e8f0 !important; font-weight: 500 !important; }
          .badge { border: 1px solid rgba(0,0,0,0.1) !important; }
        ` }} />
        <Providers>
          {children}
        </Providers>
      </body>
    </html>
  );
}
