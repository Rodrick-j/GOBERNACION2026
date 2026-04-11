import Link from 'next/link'
import dynamic from 'next/dynamic'
const RegistrationStepper = dynamic(() => import('@/components/RegistrationStepper'), { ssr: false })
import { Shield, ArrowLeft } from 'lucide-react'

export default function RegistroPage() {
    return (
        <main className="h-screen flex flex-col bg-gradient-to-br from-white to-gray-50 overflow-hidden">
            {/* Compact Header */}
            <header className="bg-red-700 text-white py-2 shadow-md flex-shrink-0 border-b-4 border-yellow-500">
                <div className="container mx-auto px-4">
                    <div className="flex items-center justify-between">
                        <Link href="/" className="group flex items-center gap-2 hover:opacity-80 transition-all">
                            <div className="bg-white/10 p-1.5 rounded-full group-hover:bg-white/20 transition-colors">
                                <ArrowLeft className="w-4 h-4 text-yellow-400" />
                            </div>
                            <span className="text-xs font-black uppercase tracking-tight">SALIR</span>
                        </Link>
                        
                        <div className="flex items-center gap-2">
                            <div className="bg-white p-0.5 rounded-lg">
                                <img src="/logo-jachajakisa.png" alt="Logo" className="h-7 w-auto" />
                            </div>
                            <h1 className="text-sm font-black uppercase tracking-tighter text-yellow-400">Jach'a Oruro</h1>
                        </div>
                        
                        <div className="hidden sm:block">
                            <div className="badge border-white/20 bg-white/10 text-[9px] py-0.5 px-2 rounded-full text-white font-bold uppercase">Empadronamiento</div>
                        </div>
                    </div>
                </div>
            </header>

            {/* Main Content - No Scroll & Compact */}
            <section className="flex-1 flex flex-col justify-start pt-1 container mx-auto px-2 overflow-y-auto">
                <div className="max-w-xl mx-auto w-full">
                    <RegistrationStepper />
                </div>
            </section>
        </main>
    )
}
