'use client'
import Link from 'next/link'
import { Shield, Zap, Lock, UserCheck, ArrowRight, Award } from 'lucide-react'
import Image from 'next/image'

export default function Home() {
    return (
        <main className="h-screen flex flex-col bg-white overflow-hidden font-sans">
            {/* Cabecera Institucional */}
            <header className="bg-red-700 text-white py-2 shadow-md flex-shrink-0 border-b-4 border-yellow-500">
                <div className="container mx-auto px-6">
                    <div className="flex items-center justify-between">
                        <div className="flex items-center gap-3">
                            <div className="bg-white p-1 rounded-lg">
                                <img src="/logo-jachajakisa.png" alt="Logo" className="h-7 w-auto object-contain" />
                            </div>
                            <div>
                                <h1 className="text-lg font-black tracking-tight leading-none uppercase">JACH'A ORURO</h1>
                                <p className="text-[9px] uppercase font-bold text-yellow-400 tracking-widest leading-none mt-1">Registro Oficial 2026</p>
                            </div>
                        </div>
                        <div className="hidden sm:block">
                            <div className="badge border-white/20 bg-white/10 text-[9px] py-1 px-3 rounded-full text-white font-bold uppercase tracking-tighter text-yellow-400">Sincronizado</div>
                        </div>
                    </div>
                </div>
            </header>

            {/* Contenido Principal (Cero Scroll Mejorado con Brillo) */}
            <section className="flex-1 flex flex-col items-center justify-center container mx-auto px-6 relative py-1">
                {/* Fondo decorativo (Marca de agua sutil) */}
                <div className="absolute inset-0 flex items-center justify-center opacity-[0.012] pointer-events-none">
                    <img src="/logo-jachajakisa.png" alt="BG" className="w-[600px] h-auto scale-110" />
                </div>

                <div className="max-w-3xl w-full text-center z-10">
                    {/* Logo Grande Central (Con Brillo Pulsante) */}
                    <div className="flex justify-center mb-6">
                        <div className="relative">
                            <div className="absolute -inset-6 bg-red-600/20 rounded-full blur-3xl animate-pulse"></div>
                            <div className="relative bg-white p-6 rounded-[2.5rem] shadow-2xl border-2 border-gray-50/50">
                                <img src="/logo-jachajakisa.png" alt="JACHA LOGO" className="h-24 md:h-32 w-auto animate-float" />
                            </div>
                        </div>
                    </div>

                    {/* Títulos (Compacto para resaltar badges) */}
                    <div className="space-y-4 mb-8 text-shadow-sm">
                        <h2 className="text-4xl md:text-6xl font-black text-gray-900 leading-[0.85] uppercase tracking-tighter">
                            Sistema de <br/>
                            <span className="text-red-700">Control Electoral</span> <br/>
                            <span className="text-yellow-600 drop-shadow-sm">Reporte de Actas</span>
                        </h2>
                        <div className="w-20 h-1.5 bg-red-700 mx-auto rounded-full shadow-lg"></div>
                    </div>

                    {/* Botón CTA (Brillo sutil) */}
                    <div className="flex flex-col items-center gap-2 mb-6">
                        <Link
                            href="/registro"
                            className="group relative inline-flex items-center justify-center px-16 py-4 font-black transition-all duration-300 bg-red-700 text-white rounded-3xl hover:bg-black shadow-[0_10px_30px_rgba(185,28,28,0.4),0_6px_0_rgb(153,27,27)] active:translate-y-1 active:shadow-none"
                        >
                            <span className="text-xl md:text-3xl uppercase tracking-tighter">Comenzar Ahora</span>
                            <ArrowRight className="ml-3 w-7 h-7 text-yellow-400 group-hover:translate-x-2 transition-transform" />
                        </Link>
                    </div>

                    {/* BADGES CON BRILLO (GLOW) Y TAMAÑO MEJORADO */}
                    <div className="grid grid-cols-3 gap-4 md:gap-8 mt-2 max-w-2xl mx-auto px-2">
                        {/* Seguridad */}
                        <div className="group flex flex-col items-center gap-2 p-5 bg-white rounded-[2.5rem] border-2 border-red-50 shadow-[0_0_20px_rgba(185,28,28,0.08)] hover:shadow-[0_0_30px_rgba(185,28,28,0.2)] transition-all duration-300 transform hover:-translate-y-2">
                           <div className="p-3 bg-red-600 rounded-2xl shadow-lg shadow-red-200 group-hover:rotate-12 transition-transform">
                               <Lock className="w-6 h-6 text-white" />
                           </div>
                           <span className="text-[10px] md:text-xs font-black text-gray-900 uppercase tracking-tighter text-center leading-tight">Seguridad <br/> Encriptada</span>
                        </div>

                        {/* Proceso */}
                        <div className="group flex flex-col items-center gap-2 p-5 bg-white rounded-[2.5rem] border-2 border-yellow-50 shadow-[0_0_20px_rgba(234,179,8,0.08)] hover:shadow-[0_0_30px_rgba(234,179,8,0.25)] transition-all duration-300 transform hover:-translate-y-2">
                           <div className="p-3 bg-yellow-500 rounded-2xl shadow-lg shadow-yellow-200 group-hover:rotate-12 transition-transform">
                               <Zap className="w-6 h-6 text-white" />
                           </div>
                           <span className="text-[10px] md:text-xs font-black text-gray-900 uppercase tracking-tighter text-center leading-tight">Proceso <br/> Instantáneo</span>
                        </div>

                        {/* Aval */}
                        <div className="group flex flex-col items-center gap-2 p-5 bg-white rounded-[2.5rem] border-2 border-blue-50 shadow-[0_0_20px_rgba(30,64,175,0.08)] hover:shadow-[0_0_30px_rgba(30,64,175,0.2)] transition-all duration-300 transform hover:-translate-y-2">
                           <div className="p-3 bg-blue-700 rounded-2xl shadow-lg shadow-blue-200 group-hover:rotate-12 transition-transform">
                               <Award className="w-6 h-6 text-white" />
                           </div>
                           <span className="text-[10px] md:text-xs font-black text-gray-900 uppercase tracking-tighter text-center leading-tight">Aval <br/> Institucional</span>
                        </div>
                    </div>
                </div>
            </section>

            {/* Footer Minimalista (Ultra-compacto) */}
            <footer className="py-4 border-t border-gray-100 flex-shrink-0 bg-white">
                <div className="container mx-auto px-10 flex justify-between items-center text-gray-300 uppercase font-black text-[10px]">
                    <p className="tracking-widest">
                        Plataforma Oficial © 2026
                    </p>
                    <div className="flex items-center gap-2">
                        <div className="w-2 h-2 bg-green-500 rounded-full animate-ping"></div>
                        <span className="text-green-600">Sistema En Línea</span>
                    </div>
                </div>
            </footer>

            <style jsx>{`
                .animate-float {
                    animation: float 6s ease-in-out infinite;
                }
                @keyframes float {
                    0%, 100% { transform: translateY(0px) rotate(0deg); }
                    50% { transform: translateY(-12px) rotate(2deg); }
                }
            `}</style>
        </main>
    )
}
