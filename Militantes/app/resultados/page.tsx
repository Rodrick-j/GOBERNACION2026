import Link from 'next/link'
import dynamic from 'next/dynamic'
const ResultadosActaForm = dynamic(() => import('@/components/ResultadosActaForm'), { ssr: false })
import { PieChart, ArrowLeft } from 'lucide-react'

export default function ResultadosPage() {
    return (
        <main className="h-screen flex flex-col bg-white overflow-hidden">
            {/* Compact Header */}
            <header className="bg-red-700 text-white py-2 shadow-md shrink-0 border-b border-yellow-500">
                <div className="container mx-auto px-4">
                    <div className="flex items-center justify-between">
                        <Link href="/" className="flex items-center gap-2 hover:opacity-80 transition-all">
                            <div className="bg-white/10 p-1.5 rounded-full">
                                <ArrowLeft className="w-4 h-4 text-yellow-400" />
                            </div>
                            <span className="text-xs font-bold tracking-tight">SALIR</span>
                        </Link>
                        
                        <div className="flex items-center gap-3">
                            <div className="relative">
                                <div className="relative w-10 h-10 md:w-12 md:h-12 border-2 border-yellow-400 rounded-full overflow-hidden shadow-sm bg-white shrink-0">
                                    <img 
                                        src="/lider-edgar.png" 
                                        alt="Edgar Sanchez" 
                                        className="w-full h-full object-cover scale-110"
                                    />
                                </div>
                                <div className="absolute -bottom-0.5 -right-0.5 bg-yellow-500 w-3 h-3 rounded-full border-2 border-red-700 flex items-center justify-center">
                                    <div className="w-1 h-1 bg-white rounded-full animate-pulse" />
                                </div>
                            </div>
                            <div>
                                <h1 className="text-sm font-black uppercase text-yellow-400 leading-none">CONTEO OFICIAL</h1>
                                <p className="text-[9px] font-bold opacity-90 uppercase tracking-tighter text-white">LÍDER: EDGAR SANCHEZ</p>
                            </div>
                        </div>

                        <div className="flex flex-col items-end leading-none">
                            <div className="text-[9px] font-black text-yellow-400">JACH'A</div>
                            <div className="text-[9px] font-black text-white">ORURO</div>
                        </div>
                    </div>
                </div>
            </header>

            {/* Main Content Area - Optimized for Zero Scroll */}
            <div className="flex-1 overflow-y-auto px-1 pt-0.5 pb-2">
                <div className="max-w-2xl mx-auto">
                    <ResultadosActaForm />
                </div>
            </div>
        </main>
    )
}
