import type { Metadata, Viewport } from 'next'
import './globals.css'

export const viewport: Viewport = {
    themeColor: '#E60000',
    width: 'device-width',
    initialScale: 1,
    maximumScale: 1,
}

export const metadata: Metadata = {
    title: 'Jach\'a Oruro - Registro de Militantes',
    description: 'Sistema de empadronamiento biométrico para el partido político Jach\'a Oruro',
    manifest: '/manifest.json',
    appleWebApp: {
        capable: true,
        statusBarStyle: 'default',
        title: 'Jach\'a Oruro',
    },
}

export default function RootLayout({
    children,
}: {
    children: React.ReactNode
}) {
    return (
        <html lang="es">
            <head>
                <link rel="icon" href="/logo-jachajakisa.png" type="image/png" />
                <script dangerouslySetInnerHTML={{
                    __html: `
                    window.addEventListener('unhandledrejection', (event) => {
                      if (event.reason?.message?.includes('MetaMask') || event.reason?.message?.includes('extension')) {
                        event.preventDefault();
                      }
                    });
                    window.onerror = function(message, source, lineno, colno, error) {
                      if (message.includes('MetaMask') || message.includes('extension') || (source && source.includes('extension'))) {
                        return true; // Suprime el error
                      }
                    };
                    `
                }} />
                {/* PWA Temporalmente Desactivada en Desarrollo: <script src="/register-sw.js" defer></script> */}
            </head>
            <body>{children}</body>
        </html>
    )
}
