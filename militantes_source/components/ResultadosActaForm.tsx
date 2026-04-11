'use client';

import React, { useState, useEffect } from 'react';
import { useRouter, useSearchParams } from 'next/navigation';
import Alert from './ui/Alert';
import DocumentCapture from './biometric/DocumentCapture';
import { supabase } from '@/lib/supabase';
import { compressImage } from '@/lib/image-utils';
import { 
    Send, Loader, FileText, CheckCircle, User, 
    Image as ImageIcon, Check, Zap, MapPin, 
    AlertTriangle, X, ShieldCheck, Camera
} from 'lucide-react';

// Auxiliar para limpiar nombres de carpetas
const slugify = (text: string) => {
    return text
        .toString()
        .toLowerCase()
        .trim()
        .replace(/\s+/g, '-')           // Reemplazar espacios por -
        .replace(/[^\w\-]+/g, '')       // Eliminar caracteres no deseados
        .replace(/\-\-+/g, '-');        // Reemplazar múltiples - por uno solo
};

export default function ResultadosActaForm() {
    const router = useRouter();
    const searchParams = useSearchParams();
    
    // Form and Workflow State
    const [submitting, setSubmitting] = useState(false);
    const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning' | 'info', message: string } | null>(null);
    const [step, setStep] = useState<'votos' | 'fotos'>('votos');
    const [resultId, setResultId] = useState<number | null>(null);
    const [showConfirm, setShowConfirm] = useState(false);

    // Votes State
    const [votosJacha, setVotosJacha] = useState<string>('');
    const [votosPatria, setVotosPatria] = useState<string>('');
    const [votosBlancos, setVotosBlancos] = useState<string>('');
    const [votosNulos, setVotosNulos] = useState<string>('');
    const [votosNoUtilizadas, setVotosNoUtilizadas] = useState<string>('');
    
    // Photos State
    const [fotoActa, setFotoActa] = useState<File | null>(null);
    const [fotoActaURL, setFotoActaURL] = useState<string>('');

    // Metadata Territorial para el Storage
    const [territorialInfo, setTerritorialInfo] = useState<{
        municipio: string;
        recintoId: number;
        recintoNombre: string;
        mesaNumero: string;
    } | null>(null);

    // MODO PRUEBA / DINÁMICO
    const [ci, setCi] = useState(searchParams.get('ci') || '');
    const [mesaData, setMesaData] = useState<{ id: number, numero: number, recinto: string, nombreCompleto?: string } | null>(null);
    const [initialized, setInitialized] = useState(false);
    const [checkingCi, setCheckingCi] = useState(false);
    const [notFound, setNotFound] = useState(false);

    // Auto-lookup CI from URL or State
    useEffect(() => {
        if (ci && !initialized) {
            handleLookupCi(ci);
            setInitialized(true);
        }
    }, [ci, initialized]);

    const handleLookupCi = async (val: string) => {
        setCi(val);
        setNotFound(false);
        if (val.length < 4) return;
        setCheckingCi(true);
        try {
            // Consulta profunda para obtener toda la jerarquía territorial para el Storage
            const { data: mil, error } = await supabase
                .from('militantes')
                .select(`
                    nombre, 
                    apellido_paterno, 
                    mesa_id, 
                    mesas (
                        numero, 
                        recinto_id, 
                        recintos (
                            id, 
                            nombre, 
                            zonas (
                                id, 
                                nombre, 
                                municipios (
                                    id, 
                                    nombre
                                )
                            )
                        )
                    )
                `)
                .eq('ci', val)
                .maybeSingle();
            
            if (mil && mil.mesas) {
                const mesa = mil.mesas as any;
                const recinto = mesa.recintos;
                const municipioObj = recinto?.zonas?.municipios;

                setMesaData({ 
                    id: mil.mesa_id, 
                    numero: mesa.numero, 
                    recinto: recinto?.nombre || 'Recinto No Definido',
                    nombreCompleto: `${mil.nombre} ${mil.apellido_paterno}`
                });

                setTerritorialInfo({
                    municipio: municipioObj?.nombre || 'desconocido',
                    recintoId: recinto?.id || 0,
                    recintoNombre: recinto?.nombre || 'sin-nombre',
                    mesaNumero: mesa.numero
                });

                setNotFound(false);
            } else {
                setMesaData(null);
                setNotFound(true);
            }
        } catch (e: any) {
            setMesaData(null);
            setNotFound(true);
        } finally {
            setCheckingCi(false);
        }
    };

    const handleLogout = () => {
        localStorage.removeItem('jach_delegate_session');
        router.push('/');
    };

    const randomize = () => {
        setVotosJacha(Math.floor(Math.random() * 200).toString());
        setVotosPatria(Math.floor(Math.random() * 20).toString());
        setVotosBlancos(Math.floor(Math.random() * 10).toString());
        setVotosNulos(Math.floor(Math.random() * 10).toString());
        setVotosNoUtilizadas(Math.floor(Math.random() * 50).toString());
    };

    const confirmAndSend = () => {
        if (votosJacha === '' || votosPatria === '' || votosBlancos === '' || votosNulos === '' || votosNoUtilizadas === '') {
            return setAlert({ type: 'error', message: 'Debe ingresar todos los votos (incluyendo no utilizadas).' });
        }
        setShowConfirm(true);
    };

    const handleActualSendVotes = async () => {
        setShowConfirm(false);
        setSubmitting(true);
        setAlert({ type: 'info', message: 'Enviando resultados...' });

        try {
            const payload = {
                eleccion_id: 1,
                mesa_id: mesaData?.id || 1,
                votos_jachajakisa: parseInt(votosJacha),
                votos_patria: parseInt(votosPatria),
                votos_blancos: parseInt(votosBlancos),
                votos_nulos: parseInt(votosNulos),
                papeletas_no_utilizadas: parseInt(votosNoUtilizadas),
                estado: 'cargado'
            };

            const { data, error } = await supabase
                .from('resultados_mesa')
                .upsert([payload], { onConflict: 'eleccion_id,mesa_id' })
                .select('id')
                .single();

            if (error) {
                const { data: retryData, error: retryError } = await supabase
                    .from('resultados_mesa')
                    .insert([payload])
                    .select('id')
                    .single();
                if (retryError) throw retryError;
                setResultId(retryData.id);
            } else {
                setResultId(data.id);
            }
            setAlert({ type: 'success', message: '¡Votos registrados! Proceda a las evidencias.' });
            setStep('fotos');
        } catch (error: any) {
            setAlert({ type: 'error', message: `Error: ${error.message}` });
        } finally {
            setSubmitting(false);
        }
    };

    const handleSendPhotos = async () => {
        // Ahora la foto del ACTA es la OBLIGATORIA
        if (!fotoActa) {
            return setAlert({ type: 'error', message: 'La fotografía del Acta es obligatoria.' });
        }
        if (!resultId || !territorialInfo) return setAlert({ type: 'error', message: 'Error de sincronización.' });

        setSubmitting(true);
        setAlert({ type: 'info', message: 'Procesando y organizando evidencias...' });

        try {
            const muniSlug = slugify(territorialInfo.municipio);
            const basePath = `${muniSlug}/recinto_${territorialInfo.recintoId}/mesa_${territorialInfo.mesaNumero}`;

            const uploadTask = async (file: File, type: 'acta') => {
                const compressed = await compressImage(file, 1024, 1024, 0.7);
                const fileExt = compressed.name.split('.').pop() || 'jpg';
                const fullPath = `${basePath}/${type}_${Date.now()}.${fileExt}`;
                
                const { error: uploadError } = await supabase.storage
                    .from('gobernacion-docs')
                    .upload(fullPath, compressed);
                
                if (uploadError) throw uploadError;
                
                const { data: { publicUrl } } = supabase.storage
                    .from('gobernacion-docs')
                    .getPublicUrl(fullPath);
                
                return publicUrl;
            };

            // Ejecutamos subida del Acta
            let publicUrlActa = await uploadTask(fotoActa, 'acta');

            // Actualizar registro en DB
            const updateData: any = { 
                acta_url: publicUrlActa,
                estado: 'completado' 
            };

            const { error: updateError } = await supabase
                .from('resultados_mesa')
                .update(updateData)
                .eq('id', resultId);

            if (updateError) throw updateError;

            setAlert({ type: 'success', message: '¡Acta subida con éxito! Registro completado.' });
            setTimeout(() => router.push('/'), 2000);

        } catch (error: any) {
            setAlert({ type: 'error', message: `Error subiendo fotos: ${error.message}` });
        } finally {
            setSubmitting(false);
        }
    };

    return (
        <div className="max-w-2xl mx-auto space-y-4 bg-white p-4 md:p-6 rounded-[2.5rem] shadow-2xl border border-gray-100 relative mb-6">
            
            {showConfirm && (
                <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/60 backdrop-blur-md animate-in fade-in duration-300">
                    <div className="bg-white w-full max-w-sm rounded-[2.5rem] p-8 shadow-2xl border-4 border-yellow-400 space-y-6 animate-in zoom-in-95 duration-300">
                        <div className="text-center space-y-2">
                            <div className="w-16 h-16 bg-yellow-50 rounded-full flex items-center justify-center mx-auto mb-4 border-2 border-yellow-400">
                                <AlertTriangle className="w-8 h-8 text-yellow-500" />
                            </div>
                            <h3 className="text-xl font-black text-gray-900 uppercase">¿Estás Seguro?</h3>
                            <p className="text-[11px] font-bold text-gray-500 uppercase leading-relaxed">
                                Una vez enviados, los votos serán oficiales y <span className="text-red-700 underline">no podrás modificarlos</span>.
                            </p>
                        </div>
                        
                        <div className="bg-gray-50 p-4 rounded-2xl grid grid-cols-2 gap-3 border border-gray-100">
                            {[
                                { l: "Jacha", v: votosJacha, c: "text-red-700" },
                                { l: "Patria", v: votosPatria, c: "text-orange-500" },
                                { l: "Blancos", v: votosBlancos, c: "text-slate-600" },
                                { l: "Nulos", v: votosNulos, c: "text-stone-600" },
                                { l: "No Usadas", v: votosNoUtilizadas, c: "text-blue-600" }
                            ].map(item => (
                                <div key={item.l} className="text-center bg-white p-2 rounded-xl border border-gray-100 shadow-sm">
                                    <div className="text-[9px] font-black uppercase text-gray-400">{item.l}</div>
                                    <div className={`text-xl font-black ${item.c}`}>{item.v}</div>
                                </div>
                            ))}
                        </div>

                        <div className="flex flex-col gap-3 pt-2">
                            <button 
                                onClick={handleActualSendVotes}
                                className="w-full bg-red-700 text-white font-black py-4 rounded-2xl shadow-lg shadow-red-700/20 flex items-center justify-center gap-2 text-sm uppercase tracking-widest hover:bg-black transition-all"
                            >
                                <CheckCircle className="w-5 h-5" />
                                SÍ, ENVIAR DATOS
                            </button>
                            <button 
                                onClick={() => setShowConfirm(false)}
                                className="w-full bg-gray-100 text-gray-500 font-black py-3 rounded-2xl text-[10px] uppercase tracking-widest hover:bg-gray-200 transition-all"
                            >
                                REVISAR NUEVAMENTE
                            </button>
                        </div>
                    </div>
                </div>
            )}

            {alert && (
                <div className="animate-in fade-in slide-in-from-top-2 duration-300">
                    <Alert type={alert.type} message={alert.message} onClose={() => setAlert(null)} />
                </div>
            )}

            <div className="flex flex-col gap-3 border-b-2 border-red-50 pb-4">
                <div className="flex items-center justify-between">
                    <div className="flex items-center gap-3">
                        <div className="bg-red-700/10 p-2 rounded-2xl">
                            <FileText className="w-6 h-6 text-red-700" />
                        </div>
                        <div>
                            <h2 className="text-md font-black text-gray-900 uppercase tracking-tighter leading-none">Ventana de Votación</h2>
                            <div className="flex items-center gap-2 mt-1.5">
                                <span className="bg-yellow-400 text-red-900 px-2 py-0.5 rounded-full text-[9px] font-black uppercase tracking-tighter animate-pulse shadow-sm">
                                    Recordatorio: Máx 260 Votos por Mesa
                                </span>
                            </div>
                        </div>
                    </div>
                    <button 
                        onClick={handleLogout}
                        className="bg-gray-100 hover:bg-red-50 text-gray-400 px-3 py-1.5 rounded-xl text-[9px] font-black uppercase transition-all"
                    >
                        Salir
                    </button>
                </div>

                {mesaData && (
                    <div className="flex flex-wrap items-center justify-center gap-2 md:gap-3 py-1 animate-in fade-in zoom-in-95 duration-500">
                        <div className="flex items-center gap-1.5 bg-green-50 text-green-700 px-3 py-1 rounded-full border border-green-100">
                            <User className="w-3 h-3" />
                            <span className="text-[10px] font-black uppercase tracking-tight">{(mesaData as any).nombreCompleto}</span>
                        </div>
                        <div className="flex items-center gap-1.5 bg-red-50 text-red-700 px-3 py-1 rounded-full border border-red-100 font-black text-[10px]">
                            MESA {(mesaData as any).numero}
                        </div>
                        <div className="flex items-center gap-1.5 bg-gray-50 text-gray-500 px-3 py-1 rounded-full border border-gray-100 text-[9px] font-bold">
                            <MapPin className="w-3 h-3" />
                            {(mesaData as any).recinto?.toUpperCase()}
                        </div>
                    </div>
                )}
            </div>

            <div className="flex justify-between items-center px-1">
                <div className="flex gap-1">
                    <div className={`w-8 h-1.5 rounded-full ${step === 'votos' ? 'bg-red-700 animate-pulse' : 'bg-green-500'}`}></div>
                    <div className={`w-8 h-1.5 rounded-full ${step === 'fotos' ? 'bg-red-700 animate-pulse' : 'bg-gray-200'}`}></div>
                </div>
                {mesaData && step === 'votos' && (
                    <button onClick={randomize} className="bg-gray-50 hover:bg-yellow-400 p-2 rounded-xl transition-all">
                        <Zap className="w-4 h-4 text-gray-300 hover:text-red-700" />
                    </button>
                )}
            </div>

            {/* CONTADOR DE VOTOS EN TIEMPO REAL */}
            {step === 'votos' && (mesaData && (!isJefe || mesaManualValid)) && (
                <div className="animate-in fade-in zoom-in-95 duration-500">
                    {(() => {
                        const total = (parseInt(votosJacha) || 0) + (parseInt(votosPatria) || 0) + (parseInt(votosBlancos) || 0) + (parseInt(votosNulos) || 0);
                        const isOver = total > 260;
                        const isPerfect = total === 260;
                        
                        return (
                            <div className={`p-4 rounded-3xl border-4 transition-all duration-500 flex items-center justify-between ${
                                isOver ? 'bg-red-50 border-red-600 shadow-[0_0_20px_rgba(220,38,38,0.2)]' : 
                                isPerfect ? 'bg-green-50 border-green-600' : 'bg-gray-50 border-gray-200'
                            }`}>
                                <div className="flex items-center gap-3">
                                    <div className={`p-2 rounded-2xl text-white ${isOver ? 'bg-red-600' : isPerfect ? 'bg-green-600' : 'bg-gray-400'}`}>
                                        <CheckCircle size={20} />
                                    </div>
                                    <div>
                                        <p className={`text-[10px] font-black uppercase tracking-tight ${isOver ? 'text-red-700' : 'text-gray-500'}`}>
                                            {isOver ? '¡EXCESO DE VOTOS!' : 'TOTAL VOTOS EMITIDOS'}
                                        </p>
                                        <p className={`text-2xl font-black leading-none ${isOver ? 'text-red-700' : isPerfect ? 'text-green-700' : 'text-gray-900'}`}>
                                            {total} <span className="text-sm text-gray-400 font-bold">/ 260</span>
                                        </p>
                                    </div>
                                </div>
                                <div className="text-right">
                                    <div className="flex gap-1 mb-1">
                                        {[...Array(10)].map((_, i) => (
                                            <div key={i} className={`h-1.5 w-3 rounded-full ${
                                                total >= (i + 1) * 26 ? (isOver ? 'bg-red-600' : 'bg-green-600') : 'bg-gray-200'
                                            }`} />
                                        ))}
                                    </div>
                                    <p className={`text-[9px] font-black uppercase ${isOver ? 'text-red-600 animate-pulse' : 'text-gray-400'}`}>
                                        {isOver ? `BORRAR ${total - 260} VOTOS` : isPerfect ? 'MESA COMPLETA' : `FALTAN ${260 - total} PARA EL LÍMITE`}
                                    </p>
                                </div>
                            </div>
                        );
                    })()}
                </div>
            )}

            {step === 'votos' ? (
                <div className="space-y-4 animate-in fade-in slide-in-from-right-4 duration-500">
                    <div className="grid grid-cols-2 gap-4">
                        <VoteInput label="JACH'A" value={votosJacha} onChange={setVotosJacha} color="bg-[#FF0000]" borderColor="border-[#FFF000]" />
                        <VoteInput label="PATRIA" value={votosPatria} onChange={setVotosPatria} color="bg-[#FF8A00]" borderColor="border-[#FFD600]" />
                        <VoteInput label="BLANCOS" value={votosBlancos} onChange={setVotosBlancos} color="bg-[#00D1FF]" borderColor="border-[#FFFFFF]" small />
                        <VoteInput label="NULOS" value={votosNulos} onChange={setVotosNulos} color="bg-[#DFFF00]" borderColor="border-[#000000]" small darkText />
                        <div className="col-span-2">
                            <VoteInput label="PAPELETAS NO UTILIZADAS (SOBRANTES)" value={votosNoUtilizadas} onChange={setVotosNoUtilizadas} color="bg-[#A800FF]" borderColor="border-[#00F0FF]" small />
                        </div>
                    </div>

                    {((parseInt(votosJacha) || 0) + (parseInt(votosPatria) || 0) + (parseInt(votosBlancos) || 0) + (parseInt(votosNulos) || 0)) > 260 && (
                        <div className="bg-red-50 border-2 border-red-200 p-4 rounded-2xl flex items-center gap-3 animate-bounce">
                            <AlertTriangle className="w-6 h-6 text-red-600" />
                            <p className="text-red-700 font-black text-[11px] uppercase tracking-wider">
                                ¡ERROR! TOTAL EXCEDE 260 VOTOS. VERIFIQUE LOS DATOS.
                            </p>
                        </div>
                    )}

                    <button 
                        onClick={confirmAndSend}
                        disabled={submitting || ((parseInt(votosJacha) || 0) + (parseInt(votosPatria) || 0) + (parseInt(votosBlancos) || 0) + (parseInt(votosNulos) || 0)) > 260}
                        className="w-full bg-red-700 hover:bg-black text-white font-black py-5 rounded-[1.5rem] shadow-[0_8px_0_rgb(153,27,27)] active:translate-y-1 active:shadow-none transition-all flex items-center justify-center gap-3 text-xl uppercase tracking-widest disabled:bg-gray-300 disabled:shadow-none"
                    >
                        {submitting ? <Loader className="w-6 h-6 animate-spin" /> : <CheckCircle className="w-6 h-6 text-yellow-400" />}
                        ENVIAR VOTOS AHORA
                    </button>
                </div>
            ) : (
                <div className="space-y-4 animate-in fade-in slide-in-from-left-4 duration-500">
                    <div className="bg-green-50 p-4 rounded-3xl border border-green-100 shadow-sm flex items-center gap-4">
                        <div className="bg-green-600 p-3 rounded-2xl text-white shadow-lg">
                            <ShieldCheck className="w-6 h-6" />
                        </div>
                        <div>
                            <p className="text-[12px] font-black text-green-900 uppercase leading-none">VOTOS ENVIADOS CON ÉXITO</p>
                            <p className="text-[10px] font-bold text-green-600 mt-1 uppercase opacity-75">Suba las evidencias para completar su labor.</p>
                        </div>
                    </div>

                    <div className="grid grid-cols-1 gap-4">
                        <div className="relative group">
                            <DocumentCapture 
                                onPhotoCapture={(f, url) => { setFotoActa(f); setFotoActaURL(url); }} 
                                existingPhoto={fotoActaURL} 
                                label="FOTOGRAFIAR ACTA"
                            />
                            <div className="absolute top-3 right-3 bg-red-600 text-white text-[8px] font-black px-2 py-0.5 rounded-full shadow-lg flex items-center gap-1">
                                <AlertTriangle className="w-2 h-2" /> OBLIGATORIO
                            </div>
                        </div>
                    </div>

                    <button 
                        onClick={handleSendPhotos}
                        disabled={submitting || !fotoActa}
                        className="w-full bg-green-600 hover:bg-green-700 text-white font-black py-5 rounded-[1.5rem] shadow-[0_8px_0_rgb(22,101,52)] active:translate-y-1 active:shadow-none transition-all flex items-center justify-center gap-3 text-xl uppercase tracking-widest disabled:bg-gray-300"
                    >
                        {submitting ? <Loader className="w-6 h-6 animate-spin" /> : <Camera className="w-6 h-6" />}
                        {fotoActa ? 'COMPLETAR REGISTRO' : 'FALTA FOTO DEL ACTA'}
                    </button>
                </div>
            )}
        </div>
    );
}

function VoteInput({ label, value, onChange, color, borderColor, small = false }: any) {
    const textColor = 'text-black';
    const subColor = 'text-black/70';
    const inputBg = 'bg-white/30';
    const inputBorder = 'border-black/10';

    return (
        <div className={`${color} p-4 rounded-[3rem] border-4 ${borderColor} shadow-lg flex flex-col items-center group transition-transform hover:scale-[1.02]`}>
            <label className={`font-black ${subColor} ${small ? 'text-[9px]' : 'text-[11px]'} mb-1 uppercase tracking-[0.2em]`}>{label}</label>
            <input
                type="number"
                min="0"
                value={value}
                onChange={(e) => onChange(e.target.value)}
                className={`w-full ${inputBg} text-center font-black ${textColor} p-2 rounded-3xl border ${inputBorder} outline-none transition-all focus:bg-white/40 ${small ? 'text-3xl' : 'text-5xl'}`}
                placeholder="0"
            />
        </div>
    );
}
