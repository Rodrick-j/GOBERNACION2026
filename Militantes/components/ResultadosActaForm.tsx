'use client';

import React, { useState, useEffect, useRef } from 'react';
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

    const [territorialInfo, setTerritorialInfo] = useState<{
        municipio: string;
        distrito: string;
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
    const [isJefe, setIsJefe] = useState(false);
    const [mesasParaJefe, setMesasParaJefe] = useState<any[]>([]);
    const [loadingMesas, setLoadingMesas] = useState(false);
    const [mesaManual, setMesaManual] = useState<string>('');
    const [mesaManualValid, setMesaManualValid] = useState(false);
    const searchRef = useRef<string>('');

    // Auto-lookup CI from URL or State
    useEffect(() => {
        if (ci && !initialized) {
            handleLookupCi(ci);
            setInitialized(true);
        }
    }, [ci, initialized]);

    const handleLookupCi = async (val: string) => {
        searchRef.current = val;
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
                    apellido_materno,
                    mesa_id, 
                    recinto_id,
                    cargo_interno,
                    mesas (
                        numero, 
                        recinto_id, 
                        recintos (
                            id, 
                            nombre, 
                            distrito,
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
            
            if (searchRef.current !== val) return;

            if (mil) {
                const cargo = mil.cargo_interno || '';
                const jefeDetected = cargo.toUpperCase().includes('JEFE');
                setIsJefe(jefeDetected);

                if (mil.mesas) {
                    const mesa = mil.mesas as any;
                    const recinto = mesa.recintos;
                    const municipioObj = recinto?.zonas?.municipios;

                    setMesaData({ 
                        id: mil.mesa_id, 
                        numero: mesa.numero, 
                        recinto: recinto?.nombre || 'Recinto No Definido',
                        nombreCompleto: [mil.nombre, mil.apellido_paterno, mil.apellido_materno].filter(Boolean).join(' ')
                    });

                    setTerritorialInfo({
                        municipio: municipioObj?.nombre || 'desconocido',
                        distrito: recinto?.distrito || '',
                        recintoId: recinto?.id || 0,
                        recintoNombre: recinto?.nombre || 'sin-nombre',
                        mesaNumero: mesa.numero
                    });
                    setNotFound(false);
                } else if (jefeDetected) {
                    // Si es jefe pero no tiene mesa asignada, necesitamos buscar el recinto
                    // y sus mesas. Buscamos el recinto asignado al militante.
                    const { data: recData } = await supabase
                        .from('recintos')
                        .select('id, nombre, distrito, zonas(municipios(nombre))')
                        .eq('id', mil.recinto_id)
                        .single();
                    
                    if (recData) {
                        setMesaData({
                            id: 0,
                            numero: 0,
                            recinto: recData.nombre,
                            nombreCompleto: [mil.nombre, mil.apellido_paterno, mil.apellido_materno].filter(Boolean).join(' ')
                        } as any);

                        setTerritorialInfo({
                            municipio: (recData.zonas as any)?.municipios?.nombre || 'desconocido',
                            distrito: recData.distrito || '',
                            recintoId: recData.id,
                            recintoNombre: recData.nombre,
                            mesaNumero: ''
                        });
                        
                        // Cargar las mesas de este recinto
                        fetchMesasParaRecinto(recData.id);
                        setNotFound(false);
                    } else {
                        setNotFound(true);
                    }
                } else {
                    setMesaData(null);
                    setNotFound(true);
                }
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
    
    const fetchMesasParaRecinto = async (recintoId: number) => {
        setLoadingMesas(true);
        try {
            // 1. Obtener todas las mesas del recinto
            const { data: mesasData } = await supabase
                .from('mesas')
                .select('id, numero')
                .eq('recinto_id', recintoId)
                .order('numero', { ascending: true });
            
            if (!mesasData) throw new Error('No se encontraron mesas');

            // 2. Obtener cuáles ya tienen resultados cargados (para mostrar estado)
            const { data: resultsData } = await supabase
                .from('resultados_mesa')
                .select('mesa_id')
                .in('mesa_id', mesasData.map(m => m.id));
            
            const reportedIds = new Set(resultsData?.map(r => r.mesa_id) || []);

            // 3. Cruzar datos
            const mesasConEstado = mesasData.map(m => ({
                ...m,
                reportado: reportedIds.has(m.id)
            }));

            // Ordenamiento numérico real
            const sorted = mesasConEstado.sort((a, b) => parseInt(a.numero) - parseInt(b.numero));
            setMesasParaJefe(sorted);
        } catch (e) {
            console.error(e);
        } finally {
            setLoadingMesas(false);
        }
    };

    // Jefe confirma manualmente presionando el botón
    const handleConfirmMesa = () => {
        if (!mesaManual || mesaManual === '0' || mesasParaJefe.length === 0) return;
        const mesaEncontrada = mesasParaJefe.find((m: any) => m.numero.toString() === mesaManual.trim());
        if (mesaEncontrada) {
            setMesaData({
                ...mesaData,
                id: mesaEncontrada.id,
                numero: mesaEncontrada.numero
            } as any);
            setTerritorialInfo(prev => ({
                ...prev!,
                mesaNumero: mesaEncontrada.numero
            }));
            setMesaManualValid(true);
        } else {
            setMesaManualValid(false);
            setAlert({ type: 'error', message: `La Mesa ${mesaManual} no existe en este recinto. Verifique el número.` });
        }
    };

    const handleSelectMesaJefe = (mesa: any) => {
        if (!territorialInfo) return;
        setMesaData({
            ...mesaData,
            id: mesa.id,
            numero: mesa.numero
        } as any);
        setTerritorialInfo({
            ...territorialInfo,
            mesaNumero: mesa.numero
        });
    };

    const handleLogout = () => {
        localStorage.removeItem('jach_delegate_session');
        router.push('/');
    };

    const handleResetForNextMesa = () => {
        setStep('votos');
        setResultId(null);
        setVotosJacha('');
        setVotosPatria('');
        setVotosBlancos('');
        setVotosNulos('');
        setVotosNoUtilizadas('');
        setFotoActa(null);
        setFotoActaURL('');
        // Limpiamos la mesa seleccionada para volver al tablero
        setTerritorialInfo(prev => prev ? { ...prev, mesaNumero: '' } : null);
        setMesaManual(''); // Limpiar el input manual
        setMesaManualValid(false);
        // Recargamos el estado de las mesas para ver el nuevo "Verde"
        if (territorialInfo?.recintoId) fetchMesasParaRecinto(territorialInfo.recintoId);
    };

    const randomize = () => {
        setVotosJacha(Math.floor(Math.random() * 200).toString());
        setVotosPatria(Math.floor(Math.random() * 20).toString());
        setVotosBlancos(Math.floor(Math.random() * 10).toString());
        setVotosNulos(Math.floor(Math.random() * 10).toString());
        setVotosNoUtilizadas(Math.floor(Math.random() * 50).toString());
    };

    const confirmAndSend = () => {
        // Ya no obligamos a llenar todo; las vacías cuentan como 0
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
                votos_jachajakisa: parseInt(votosJacha) || 0,
                votos_patria: parseInt(votosPatria) || 0,
                votos_blancos: parseInt(votosBlancos) || 0,
                votos_nulos: parseInt(votosNulos) || 0,
                papeletas_no_utilizadas: parseInt(votosNoUtilizadas) || 0,
                estado: 'cargado',
                observacion: isJefe ? 'REPORTADO POR JEFE' : null
            };

            const { data, error } = await supabase
                .from('resultados_mesa')
                .upsert([payload], { 
                    onConflict: 'eleccion_id,mesa_id',
                    ignoreDuplicates: false 
                })
                .select('id')
                .single();

            if (error) throw error;

            setResultId(data.id);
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
            const munic = territorialInfo.municipio || 'desconocido';
            const dist = territorialInfo.distrito || '';
            const isCapital = munic.toLowerCase() === 'oruro';

            const rootFolder = isCapital && dist ? slugify(dist) : slugify(munic);
            const recintoFolder = slugify(territorialInfo.recintoNombre);
            
            const basePath = `${rootFolder}/${recintoFolder}/mesa_${territorialInfo.mesaNumero}`;

            const uploadTask = async (file: File, type: 'acta') => {
                const compressed = await compressImage(file, 1024, 1024, 0.7);
                const fileExt = compressed.name.split('.').pop() || 'jpg';
                const fullPath = `${basePath}/${type}.${fileExt}`;
                
                const { error: uploadError } = await supabase.storage
                    .from('gobernacion-docs')
                    .upload(fullPath, compressed, { upsert: true });
                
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
                <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/70 backdrop-blur-md animate-in fade-in duration-300">
                    <div className="bg-white/95 backdrop-blur-3xl w-full max-w-sm rounded-[1.5rem] p-5 shadow-[0_20px_50px_-10px_rgba(0,0,0,0.7)] border border-red-500/30 relative overflow-hidden animate-in zoom-in-95 duration-400">
                        {/* Animated Warning Bar at Top */}
                        <div className="absolute top-0 left-0 w-full bg-yellow-400 flex items-center justify-center gap-2 py-1.5 shadow-sm border-b-2 border-yellow-500">
                            <AlertTriangle className="w-4 h-4 text-red-700 animate-pulse" />
                            <span className="text-[10px] font-black uppercase text-red-800 tracking-[0.2em] animate-pulse">¡ATENCIÓN: IRREVERSIBLE!</span>
                            <AlertTriangle className="w-4 h-4 text-red-700 animate-pulse" />
                        </div>
                        
                        <div className="text-center space-y-1 mt-7">
                            <h3 className="text-[22px] font-black text-gray-900 uppercase tracking-tighter">¿Sellar Escrutinio?</h3>
                            {isJefe && (
                                <div className="inline-flex items-center gap-1.5 bg-amber-100 text-amber-800 px-3 py-1 rounded-full text-[10px] font-black uppercase mb-2 border border-amber-200">
                                    👑 REPORTE DE JEFE
                                </div>
                            )}
                            <p className="text-[10px] font-bold text-gray-500 uppercase px-2 leading-tight">
                                Estos datos serán <span className="text-red-600 font-extrabold pb-0.5 border-b border-red-600">INMODIFICABLES</span>.
                            </p>
                        </div>
                        
                        <div className="mt-4 mb-5 bg-gray-100/80 p-3 rounded-2xl shadow-inner border border-gray-200/50">
                            <div className="grid grid-cols-2 gap-3">
                                {[
                                    { l: "Jach'a", v: votosJacha, lColor: "text-red-200", nColor: "text-white", bg: "bg-gradient-to-br from-red-600 to-red-700 shadow-[0_3px_0_rgb(153,27,27)]" },
                                    { l: "Patria", v: votosPatria, lColor: "text-orange-200", nColor: "text-white", bg: "bg-gradient-to-br from-orange-500 to-orange-600 shadow-[0_3px_0_rgb(194,65,12)]" },
                                    { l: "Blancos", v: votosBlancos, lColor: "text-cyan-800", nColor: "text-cyan-950", bg: "bg-gradient-to-br from-cyan-200 to-cyan-300 shadow-[0_3px_0_rgb(6,182,212)]" },
                                    { l: "Nulos", v: votosNulos, lColor: "text-stone-600", nColor: "text-stone-900", bg: "bg-gradient-to-br from-stone-200 to-stone-300 shadow-[0_3px_0_rgb(168,162,158)]" }
                                ].map(item => (
                                    <div key={item.l} className={`flex flex-col items-center justify-center ${item.bg} py-2 rounded-xl active:translate-y-1 active:shadow-none transition-all`}>
                                        <span className={`text-[10px] font-black uppercase ${item.lColor} tracking-widest leading-none mb-0.5`}>{item.l}</span>
                                        <span className={`text-3xl font-black leading-none tracking-tighter drop-shadow-md ${item.nColor}`}>{item.v || 0}</span>
                                    </div>
                                ))}
                                <div className="col-span-2 flex items-center justify-between bg-gradient-to-r from-blue-700 to-blue-900 px-5 py-3 rounded-xl shadow-[0_4px_0_rgb(30,58,138)] active:translate-y-1 active:shadow-none transition-all">
                                    <span className="text-[11px] font-black uppercase text-blue-200 tracking-widest leading-tight">No Usadas (Sobrantes)</span>
                                    <span className="text-2xl font-black text-white leading-none drop-shadow-lg">{votosNoUtilizadas || 0}</span>
                                </div>
                            </div>
                        </div>

                        <div className="flex flex-col gap-3">
                            <button 
                                onClick={handleActualSendVotes}
                                className="w-full bg-gradient-to-br from-red-600 to-red-800 text-white font-black py-3.5 rounded-xl shadow-[0_8px_15px_-5px_rgba(220,38,38,0.5)] flex items-center justify-center gap-2 text-[13px] uppercase tracking-widest hover:scale-[1.02] active:scale-[0.98] transition-all"
                            >
                                <CheckCircle className="w-5 h-5 text-yellow-300" />
                                <span>SÍ, ENVIAR DATOS</span>
                            </button>
                            <button 
                                onClick={() => setShowConfirm(false)}
                                className="w-full bg-gradient-to-r from-yellow-400 to-orange-500 text-orange-950 font-black py-3 rounded-xl border-b-2 border-orange-600 shadow-sm text-[12px] uppercase tracking-widest hover:scale-[1.02] active:scale-[0.98] transition-all"
                            >
                                ⚠️ REVISAR ACTA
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
                        {!isJefe ? (
                            <div className="flex items-center gap-1.5 bg-red-50 text-red-700 px-3 py-1 rounded-full border border-red-100 font-black text-[10px]">
                                MESA {(mesaData as any).numero}
                            </div>
                        ) : (
                            <div className="flex items-center gap-1.5 bg-yellow-50 text-yellow-700 px-3 py-1 rounded-full border border-yellow-100 font-black text-[10px]">
                                JEFE DE RECINTO
                            </div>
                        )}
                        <div className="flex items-center gap-1.5 bg-gray-50 text-gray-500 px-3 py-1 rounded-full border border-gray-100 text-[9px] font-bold">
                            <MapPin className="w-3 h-3" />
                            {(mesaData as any).recinto?.toUpperCase()}
                        </div>
                    </div>
                )}
            </div>

            {/* Selector de Mesa para Jefes */}
            {isJefe && (!territorialInfo?.mesaNumero || territorialInfo.mesaNumero === '') && (
                <div className="space-y-4 animate-in fade-in slide-in-from-top-4 duration-500 pb-4 border-b-2 border-dashed border-gray-100">
                    <div className="bg-yellow-50 p-4 rounded-3xl border border-yellow-200 flex items-center gap-3">
                        <div className="bg-yellow-500 p-2 rounded-2xl text-white shadow-lg">
                            <Zap className="w-6 h-6" />
                        </div>
                        <div>
                            <p className="text-[12px] font-black text-yellow-900 uppercase leading-none">Modo Jefe de Recinto</p>
                            <p className="text-[10px] font-bold text-yellow-600 mt-1 uppercase opacity-75">Ingrese el número de mesa para reportar.</p>
                        </div>
                    </div>
                </div>
            )}

            {/* Botón para Cambiar Mesa (Solo Jefes) */}
            {isJefe && mesaManualValid && step === 'votos' && (
                <div className="flex justify-center -mt-2">
                    <button 
                        onClick={() => { setMesaManual(''); setMesaManualValid(false); setTerritorialInfo({ ...territorialInfo!, mesaNumero: '' }); }}
                        className="flex items-center gap-2 bg-gray-50 hover:bg-gray-100 text-gray-500 px-4 py-1.5 rounded-full text-[10px] font-black uppercase tracking-widest border border-gray-200 transition-all"
                    >
                        <X size={12} /> CAMBIAR MESA
                    </button>
                </div>
            )}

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
                        const total = (parseInt(votosJacha) || 0) + (parseInt(votosPatria) || 0) + (parseInt(votosBlancos) || 0) + (parseInt(votosNulos) || 0) + (parseInt(votosNoUtilizadas) || 0);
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
                checkingCi ? (
                    <div className="py-12 flex flex-col items-center justify-center space-y-4 animate-in fade-in">
                        <Loader className="w-8 h-8 animate-spin text-red-700" />
                        <p className="text-[10px] font-black text-red-700 uppercase tracking-widest animate-pulse">
                            Validando Perfil...
                        </p>
                    </div>
                ) : (!isJefe || mesaManualValid) ? (
                    <div className="space-y-4 animate-in fade-in slide-in-from-right-4 duration-500">
                        {isJefe && (
                             <div className="bg-green-50 border-2 border-green-200 p-4 rounded-3xl mb-4 flex items-center justify-between">
                                <div className="flex items-center gap-3">
                                    <div className="bg-green-600 p-2 rounded-2xl text-white">
                                        <CheckCircle size={20} />
                                    </div>
                                    <div>
                                        <p className="text-[10px] font-black text-green-800 uppercase tracking-tight">REPORTANDO MESA</p>
                                        <p className="text-2xl font-black text-green-900 leading-none">{mesaManual}</p>
                                    </div>
                                </div>
                                <div className="text-right">
                                    <p className="text-[9px] font-bold text-green-600 uppercase">Estado</p>
                                    <p className={`text-[10px] font-black uppercase ${mesasParaJefe.find(m => m.numero.toString() === mesaManual)?.reportado ? 'text-orange-600' : 'text-green-600'}`}>
                                        {mesasParaJefe.find(m => m.numero.toString() === mesaManual)?.reportado ? 'YA REPORTADA (SOBRESCRRIBIR)' : 'PENDIENTE'}
                                    </p>
                                </div>
                             </div>
                        )}
                        <div className="grid grid-cols-2 gap-4">
                            <VoteInput label="JACH'A" value={votosJacha} onChange={setVotosJacha} color="bg-[#E60000]" borderColor="border-[#FFF000]" logoSrc="/jacha-circular.png" />
                            <VoteInput label="PATRIA" value={votosPatria} onChange={setVotosPatria} color="bg-[#FF8A00]" borderColor="border-[#FFD600]" logoSrc="/patria-circular.png" />
                            <VoteInput label="BLANCOS" value={votosBlancos} onChange={setVotosBlancos} color="bg-[#00D1FF]" borderColor="border-[#FFFFFF]" small />
                            <VoteInput label="NULOS" value={votosNulos} onChange={setVotosNulos} color="bg-[#4B5563]" borderColor="border-[#9CA3AF]" small darkText />
                            <div className="col-span-2 flex justify-center">
                                <div className="w-full max-w-[280px]">
                                    <VoteInput label="PAPELETAS NO UTILIZADAS (SOBRANTES)" value={votosNoUtilizadas} onChange={setVotosNoUtilizadas} color="bg-[#1E40AF]" borderColor="border-[#60A5FA]" small />
                                </div>
                            </div>
                        </div>

                    {((parseInt(votosJacha) || 0) + (parseInt(votosPatria) || 0) + (parseInt(votosBlancos) || 0) + (parseInt(votosNulos) || 0) + (parseInt(votosNoUtilizadas) || 0)) > 260 && (
                        <div className="bg-red-50 border-2 border-red-200 p-4 rounded-2xl flex items-center gap-3 animate-bounce">
                            <AlertTriangle className="w-6 h-6 text-red-600" />
                            <p className="text-red-700 font-black text-[11px] uppercase tracking-wider">
                                ¡ERROR! TOTAL EXCEDE 260 VOTOS. VERIFIQUE LOS DATOS.
                            </p>
                        </div>
                    )}

                        <button 
                            onClick={confirmAndSend}
                            disabled={submitting || ((parseInt(votosJacha) || 0) + (parseInt(votosPatria) || 0) + (parseInt(votosBlancos) || 0) + (parseInt(votosNulos) || 0) + (parseInt(votosNoUtilizadas) || 0)) > 260}
                            className="w-full bg-red-700 hover:bg-black text-white font-black py-5 rounded-[1.5rem] shadow-[0_8px_0_rgb(153,27,27)] active:translate-y-1 active:shadow-none transition-all flex items-center justify-center gap-3 text-xl uppercase tracking-widest disabled:bg-gray-300 disabled:shadow-none"
                        >
                            {submitting ? <Loader className="w-6 h-6 animate-spin" /> : <CheckCircle className="w-6 h-6 text-yellow-400" />}
                            ENVIAR VOTOS AHORA
                        </button>
                    </div>
                ) : (
                    <div className="py-8 flex flex-col items-center justify-center space-y-6">
                        <div className="w-full max-w-xs space-y-4">
                            <label className="text-[11px] font-black text-gray-400 uppercase tracking-[0.2em] text-center block">Escriba el Número de Mesa</label>
                            <input 
                                type="text"
                                inputMode="numeric"
                                value={mesaManual}
                                onChange={(e) => {
                                    const val = e.target.value.replace(/\D/g, '');
                                    if (val.length <= 2) setMesaManual(val);
                                }}
                                onKeyDown={(e) => {
                                    if (e.key === 'Enter') handleConfirmMesa();
                                }}
                                placeholder="--"
                                maxLength={2}
                                className="w-full bg-gray-50 border-4 border-gray-200 rounded-[2rem] py-6 text-center text-7xl font-black text-gray-900 focus:border-red-600 focus:bg-white transition-all outline-none shadow-inner"
                                autoFocus
                            />
                            <button
                                onClick={handleConfirmMesa}
                                disabled={!mesaManual || mesaManual === '0' || loadingMesas}
                                className="w-full bg-red-700 hover:bg-black disabled:bg-gray-300 disabled:shadow-none text-white font-black py-5 rounded-[1.5rem] shadow-[0_6px_0_rgb(153,27,27)] active:translate-y-1 active:shadow-none transition-all flex items-center justify-center gap-3 text-lg uppercase tracking-widest"
                            >
                                {loadingMesas
                                    ? <><Loader className="w-5 h-5 animate-spin" /> Cargando...</>
                                    : <><CheckCircle className="w-5 h-5 text-yellow-400" /> INGRESAR A MESA {mesaManual || '...'}</>
                                }
                            </button>
                        </div>

                        <div className="bg-blue-50 p-4 rounded-[2rem] border border-blue-100 max-w-sm w-full text-center space-y-1">
                            <MapPin className="w-5 h-5 text-blue-500 mx-auto" />
                            <p className="text-blue-900 font-black text-[11px] uppercase">Recinto:</p>
                            <p className="text-blue-700 font-bold text-[10px] uppercase tracking-wider">{(mesaData as any)?.recinto}</p>
                        </div>
                    </div>
                )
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

                    {isJefe && (
                        <div className="pt-4 border-t-2 border-green-100 mt-4 animate-in slide-in-from-bottom-4 duration-1000">
                             <div className="text-center mb-4">
                                <p className="text-[10px] font-black text-green-700 uppercase tracking-widest">¡Excelente labor, Jefe!</p>
                                <p className="text-[11px] font-bold text-gray-400 uppercase">¿Deseas reportar otra mesa de este recinto ahora?</p>
                             </div>
                             <div className="flex flex-col gap-3">
                                <button 
                                    onClick={handleResetForNextMesa}
                                    className="w-full bg-yellow-500 hover:bg-yellow-400 text-white font-black py-4 rounded-2xl shadow-[0_8px_0_rgb(180,140,0)] active:translate-y-1 active:shadow-none transition-all flex items-center justify-center gap-3 text-sm uppercase tracking-widest"
                                >
                                    <Zap className="w-5 h-5 text-white" />
                                    SI, REPORTAR OTRA MESA
                                </button>
                                <button 
                                    onClick={handleLogout}
                                    className="w-full bg-gray-100 hover:bg-gray-200 text-gray-500 font-bold py-3 rounded-2xl text-[10px] uppercase tracking-widest transition-all"
                                >
                                    NO, FINALIZAR POR AHORA
                                </button>
                             </div>
                        </div>
                    )}
                </div>
            )}
        </div>
    );
}

function VoteInput({ label, value, onChange, color, borderColor, small = false, logoSrc }: any) {
    const textColor = 'text-blue-950'; // Color azul muy oscuro para los números
    const labelColor = 'text-white';   // Nuevo color para las etiquetas
    const inputBg = 'bg-white/60';     // Fondo más sólido para los números
    const inputBorder = 'border-black/20';

    return (
        <div className={`${color} p-1.5 rounded-[1.5rem] border-4 ${borderColor} shadow-lg flex flex-col items-center group transition-transform hover:scale-[1.02] relative min-h-[90px]`}>
            {logoSrc && (
                <div className="absolute -top-5 left-1/2 -translate-x-1/2 w-16 h-16 rounded-full bg-white p-1 shadow-2xl border-2 border-white z-20 animate-in zoom-in-75 duration-500 overflow-hidden">
                    <img 
                        src={logoSrc} 
                        alt={label} 
                        className="w-full h-full object-cover rounded-full"
                    />
                </div>
            )}
            <label className={`font-black ${labelColor} ${logoSrc ? 'text-[15px] mt-11' : (label.includes('PAPELETAS') ? 'text-[11px] mt-1' : 'text-[15px] mt-1')} uppercase tracking-tight mb-0.5 drop-shadow-md`}>{label}</label>
            <input
                type="number"
                min="0"
                value={value}
                onChange={(e) => {
                    const val = e.target.value.replace(/\D/g, '').slice(0, 3);
                    onChange(val);
                }}
                className={`w-full ${inputBg} text-center font-black ${textColor} p-0 rounded-xl border ${inputBorder} outline-none transition-all focus:bg-white/80 ${small ? 'text-4xl' : 'text-5xl'} tracking-tighter leading-none`}
                style={{ 
                    fontFamily: 'ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif',
                    height: small ? '42px' : '52px' 
                }}
                placeholder="0"
                maxLength={3}
            />
        </div>
    );
}
