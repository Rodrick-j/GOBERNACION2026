'use client';

import React, { useState, useEffect, useRef } from 'react';
import { useRouter } from 'next/navigation';
import Button from './ui/Button';
import Alert from './ui/Alert';
import { RegistrationFormData, DelegateSession } from '@/lib/types';
import { checkDuplicateCI } from '@/lib/duplicate-checker';
import { supabase } from '@/lib/supabase';
import { Send, Loader, MapPin, UserCheck, CheckSquare, ClipboardList, Shield, Eye, EyeOff } from 'lucide-react';

export default function RegistrationStepper() {
    const router = useRouter();
    const [submitting, setSubmitting] = useState(false);
    const [delegate, setDelegate] = useState<DelegateSession | null>(null);
    const [searching, setSearching] = useState(false);
    const [showPassword, setShowPassword] = useState(false);
    const [alert, setAlert] = useState<{ type: 'success' | 'error' | 'warning' | 'info', message: string } | null>(null);
    const searchRef = useRef<string>('');

    const [formData, setFormData] = useState<RegistrationFormData>({
        ci: '',
        password: '',
        consentimiento: false,
        latitud: null,
        longitud: null,
    });

    const [errors, setErrors] = useState<Record<string, string>>({});

    // Mount logic: We no longer redirect if no session, because the form itself IS the login
    useEffect(() => {
        // Just clear any old session to be safe at start of a new registration
        // localStorage.removeItem('jach_delegate_session');
    }, []);

    // Búsqueda en tiempo real del delegado
    const handleLookupDelegate = async (ciVal: string) => {
        searchRef.current = ciVal;
        if (ciVal.length < 5) {
            setDelegate(null);
            return;
        }
        
        setSearching(true);
        try {
            const { data } = await supabase
                .from('militantes')
                .select(`
                    id, ci, nombre, apellido_paterno, apellido_materno, mesa_id, recinto_id, cargo_interno,
                    recinto:recinto_id(nombre, distrito, zona:zona_id(nombre, municipio:municipio_id(nombre))),
                    mesas:mesa_id(numero)
                `)
                .eq('ci', ciVal.trim())
                .or('mesa_id.not.is.null,cargo_interno.ilike.%JEFE%')
                .maybeSingle();

            if (searchRef.current !== ciVal) return;

            if (data) {
                const recinto = (data as any)?.recinto;
                const zona = recinto?.zona;
                const muni = zona?.municipio;

                setDelegate({
                    id: data.id,
                    ci: data.ci,
                    nombre: data.nombre,
                    apellido_paterno: data.apellido_paterno,
                    apellido_materno: (data as any).apellido_materno,
                    mesa_id: data.mesa_id,
                    recinto_id: data.recinto_id,
                    cargo_interno: data.cargo_interno,
                    recinto_nombre: recinto?.nombre || 'Desconocido',
                    mesa_numero: (data.mesas as any)?.numero || 'N/A',
                    municipio: muni?.nombre || '',
                    localidad: zona?.nombre || '',
                    distrito: recinto?.distrito || ''
                });
                if (errors.ci) setErrors(prev => ({ ...prev, ci: '' }));
            } else {
                setDelegate(null);
            }
        } catch (e) {
            setDelegate(null);
        } finally {
            setSearching(false);
        }
    };

    const handlePasswordChange = (val: string) => {
        setFormData(prev => ({ ...prev, password: val }));
        if (errors.password) {
            setErrors(prev => ({ ...prev, password: '' }));
        }
    };

    const validateForm = () => {
        const newErrors: Record<string, string> = {};

        if (!formData.ci) {
            newErrors.ci = 'La cédula de identidad es obligatoria';
        } else if (formData.ci.length < 6 && formData.ci !== '2026') {
            newErrors.ci = 'La cédula debe tener al menos 6 dígitos';
        }

        if (!formData.password) {
            newErrors.password = 'La contraseña global es obligatoria';
        } else if (formData.password !== 'jacha2026') {
            newErrors.password = 'Contraseña incorrecta';
        }

        if (!formData.consentimiento) {
            newErrors.consentimiento = 'Debe confirmar la veracidad de los datos';
        }

        setErrors(newErrors);
        return Object.keys(newErrors).length === 0;
    };

    const handleSubmit = async () => {
        if (!validateForm()) return;
        setSubmitting(true);
        await submitData(0, 0);
    };

    const submitData = async (lat: number, lon: number) => {
        try {
            setAlert({ type: 'info', message: 'Verificando identidad de delegado...' });

            // 1. VERIFICAR SI CI ES DELEGADO ASIGNADO
            const { data: delegateData, error: delegateError } = await supabase
                .from('militantes')
                .select(`
                    id, ci, nombre, apellido_paterno, apellido_materno, mesa_id, recinto_id, cargo_interno,
                    recinto:recinto_id(nombre, distrito, zona:zona_id(nombre, municipio:municipio_id(nombre))),
                    mesas:mesa_id(numero)
                `)
                .eq('ci', formData.ci.trim())
                .or('mesa_id.not.is.null,cargo_interno.ilike.%JEFE%')
                .maybeSingle();

            if (delegateError) throw delegateError;

            if (!delegateData) {
                setAlert({ type: 'error', message: 'ERROR: Este carnet no está habilitado como delegado. Contacte a su coordinador.' });
                setSubmitting(false);
                return;
            }

            // Guardar sesión para la siguiente ventana
            const recintoData = (delegateData as any)?.recinto;
            const zonaData = recintoData?.zona;
            const muniData = zonaData?.municipio;

            const session: DelegateSession = {
                id: delegateData.id,
                ci: delegateData.ci,
                nombre: delegateData.nombre,
                apellido_paterno: delegateData.apellido_paterno,
                apellido_materno: (delegateData as any).apellido_materno,
                mesa_id: delegateData.mesa_id,
                recinto_id: delegateData.recinto_id,
                cargo_interno: delegateData.cargo_interno,
                recinto_nombre: recintoData?.nombre || 'Desconocido',
                mesa_numero: (delegateData.mesas as any)?.numero || 'N/A',
                municipio: muniData?.nombre || '',
                localidad: zonaData?.nombre || '',
                distrito: recintoData?.distrito || ''
            };
            localStorage.setItem('jach_delegate_session', JSON.stringify(session));

            setAlert({ type: 'info', message: 'Identidad validada. Guardando registro...' });

            setAlert({ type: 'info', message: 'Identidad validada. Guardando acceso...' });

            // 3. Preparar datos (En este caso, actualizamos el registro del propio delegado con su foto)
            const payload: any = {
                estado: 'activo'
            };

            // 4. Actualizar registro del delegado
            const { error: updateError } = await supabase
                .from('militantes')
                .update(payload)
                .eq('id', delegateData.id);
            
            if (updateError) throw updateError;

            setAlert({ 
                type: 'success',
                message: `¡Bienvenido ${delegateData.nombre}! Acceso habilitado ${session.cargo_interno?.toUpperCase().includes('JEFE') ? 'como JEFE DE RECINTO' : 'para Mesa ' + session.mesa_numero}.` 
            });
            
            setTimeout(() => {
                router.push(`/resultados?ci=${formData.ci}`);
            }, 2000);

        } catch (error: any) {
            console.error(error);
            setAlert({ type: 'error', message: `Error: ${error.message}` });
        } finally {
            setSubmitting(false);
        }
    };


    return (
        <div className="max-w-2xl mx-auto space-y-3 bg-white p-3 md:p-5 rounded-[2.5rem] shadow-2xl border border-gray-100 mb-2 relative overflow-hidden">
            {/* Cabecera de Delegado Activo */}
            {delegate && (
                <div className="bg-gray-50 -mx-3 md:-mx-5 -mt-3 md:-mt-5 p-4 mb-4 border-b border-gray-100 flex items-center justify-between">
                    <div className="flex items-center gap-3">
                        <div className="bg-red-700 p-2 rounded-xl shadow-lg">
                            <Shield className="w-4 h-4 text-white" />
                        </div>
                        <div>
                            <p className="text-[9px] font-black text-gray-400 uppercase tracking-widest leading-none mb-1">Delegado Activo</p>
                            <h4 className="text-xs font-black text-gray-900 uppercase">{delegate.nombre} {delegate.apellido_paterno} {delegate.apellido_materno}</h4>
                        </div>
                    </div>
                    <div className="flex gap-2">
                        <div className="bg-white px-3 py-1.5 rounded-xl border border-gray-200 flex items-center gap-2 shadow-sm">
                            <MapPin className="w-3 h-3 text-red-700" />
                            <span className="text-[10px] font-black text-gray-700">
                                {delegate.recinto_nombre}
                                {delegate.municipio === 'Oruro' ? (
                                    delegate.distrito ? ` — ${delegate.distrito}` : ''
                                ) : (
                                    (delegate.municipio || delegate.localidad) ? ` — ${delegate.municipio} — ${delegate.localidad}` : ''
                                )}
                            </span>
                        </div>
                        {!delegate.cargo_interno?.toUpperCase().includes('JEFE') && (
                            <div className="bg-white px-3 py-1.5 rounded-xl border border-gray-200 flex items-center gap-2 shadow-sm">
                                <ClipboardList className="w-3 h-3 text-yellow-600" />
                                <span className="text-[10px] font-black text-gray-700">Mesa {delegate.mesa_numero}</span>
                            </div>
                        )}
                    </div>
                </div>
            )}

            {alert && (
                <Alert type={alert.type} message={alert.message} onClose={() => setAlert(null)} />
            )}

            <div className="text-center pb-2 border-b-2 border-red-50">
                <h3 className="text-lg font-black text-gray-900 flex items-center justify-center gap-2 uppercase tracking-tighter">
                    <div className="bg-red-700 p-1.5 rounded-lg shadow-sm">
                        <UserCheck className="w-5 h-5 text-white" />
                    </div>
                    Registro Biométrico <span className="text-red-700">Oficial</span>
                </h3>
            </div>

            {/* 1. Carnet de Identidad Mejorado */}
            <div className="space-y-3 pt-2">
                <div className="flex items-center gap-2">
                    <div className="w-6 h-6 rounded-full bg-red-700 text-white flex items-center justify-center font-black text-xs shadow-md">1</div>
                    <label className="text-[12px] font-black text-gray-700 uppercase tracking-tight">Número de Carnet</label>
                </div>
                <div className="w-full">
                    <input
                        type="text"
                        value={formData.ci}
                        onChange={(e) => {
                            const val = e.target.value.toUpperCase(); // Permitir letras y símbolos
                            setFormData({ ...formData, ci: val });
                            handleLookupDelegate(val);
                        }}
                        className={`w-full p-4 border-2 rounded-[1.5rem] bg-gray-50 uppercase focus:ring-4 focus:ring-red-700/10 focus:border-red-700 outline-none text-2xl tracking-[0.2em] font-black text-center transition-all ${errors.ci ? 'border-red-500 bg-red-50' : 'border-gray-100 shadow-inner'}`}
                        placeholder="EJ. 1234567"
                        maxLength={11}
                    />
                    
                    {/* Badge de Delegado Compacto */}
                    <div className="h-8 mt-1 overflow-hidden transition-all duration-300">
                        {searching ? (
                            <div className="flex justify-center gap-1">
                                <span className="w-1.5 h-1.5 bg-red-400 rounded-full animate-bounce [animation-delay:-0.3s]"></span>
                                <span className="w-1.5 h-1.5 bg-red-400 rounded-full animate-bounce [animation-delay:-0.15s]"></span>
                                <span className="w-1.5 h-1.5 bg-red-400 rounded-full animate-bounce"></span>
                            </div>
                        ) : delegate ? (
                            <div className="flex items-center justify-center gap-2 text-[10px] bg-green-50 text-green-700 px-3 py-1 rounded-full border border-green-100 animate-in fade-in slide-in-from-top-1">
                                <span className="font-extrabold">{delegate.nombre} {delegate.apellido_paterno} {delegate.apellido_materno}</span>
                                <span className="w-1 h-1 bg-green-300 rounded-full"></span>
                                <span className="font-bold opacity-80">
                                    {delegate.cargo_interno?.toUpperCase().includes('JEFE') ? 'JEFE DE RECINTO' : `MESA ${delegate.mesa_numero}`}
                                </span>
                            </div>
                        ) : formData.ci.length >= 5 ? (
                            <p className="text-[9px] text-red-500 font-bold uppercase text-center">Sin acceso delegado</p>
                        ) : null}
                    </div>

                    {errors.ci && <p className="text-red-500 text-[10px] mt-1 text-center font-bold uppercase">{errors.ci}</p>}
                </div>
            </div>

            {/* 2. Contraseña Global */}
            <div className="space-y-3 pt-3 border-t-2 border-red-50">
                <div className="flex items-center gap-2">
                    <div className="w-6 h-6 rounded-full bg-red-700 text-white flex items-center justify-center font-black text-xs shadow-md">2</div>
                    <label className="text-[12px] font-black text-gray-700 uppercase tracking-tight leading-none">Contraseña de Acceso Global</label>
                </div>
                <div className="w-full relative">
                    <input
                        type={showPassword ? "text" : "password"}
                        value={formData.password}
                        autoComplete="new-password"
                        name="jacha_access_password"
                        onChange={(e) => handlePasswordChange(e.target.value)}
                        className={`w-full p-4 pr-12 border-2 rounded-[1.5rem] bg-gray-50 focus:ring-4 focus:ring-red-700/10 focus:border-red-700 outline-none text-xl tracking-[0.1em] font-black text-center transition-all ${errors.password ? 'border-red-500 bg-red-50' : 'border-gray-100 shadow-inner'}`}
                        placeholder="••••••••"
                    />
                    <button
                        type="button"
                        onClick={() => setShowPassword(!showPassword)}
                        className="absolute right-4 top-1/2 -translate-y-1/2 p-2 text-gray-400 hover:text-red-700 transition-colors"
                    >
                        {showPassword ? <EyeOff size={20} /> : <Eye size={20} />}
                    </button>
                    {errors.password && <p className="text-red-500 text-[10px] mt-1 text-center font-bold uppercase">{errors.password}</p>}
                </div>
            </div>

            {/* 3. Consentimiento & Location notice (Compacto) */}
            <div className="space-y-2 pt-2 border-t-2 border-red-50">
                <div className="flex items-center justify-between gap-2 px-1">
                    <div className="flex items-center gap-2">
                        <div className="w-6 h-6 rounded-full bg-red-700 text-white flex items-center justify-center font-black text-xs shadow-md">3</div>
                        <span className="text-[10px] font-black text-gray-800 uppercase tracking-tighter">Validación Final</span>
                    </div>
                    <div className="flex items-center gap-2 px-3 py-1.5 bg-green-50/50 rounded-full border border-green-100 shadow-sm">
                        <CheckSquare className="w-3.5 h-3.5 text-green-600" />
                        <span className="text-[9px] text-green-700 font-black uppercase tracking-tight">Vínculo Oficial</span>
                    </div>
                </div>

                <label className="flex items-center gap-3 cursor-pointer p-3 bg-white hover:bg-gray-50 rounded-2xl border-2 border-gray-100 shadow-sm transition-all group overflow-hidden relative">
                    <input
                        type="checkbox"
                        checked={formData.consentimiento}
                        onChange={(e) => setFormData({ ...formData, consentimiento: e.target.checked })}
                        className="w-5 h-5 text-red-700 rounded-lg accent-red-700 transition-all scale-110"
                    />
                    <span className="text-[11px] font-black text-gray-900 uppercase tracking-tighter leading-none group-hover:text-red-700">
                        Confirmo que los datos <br/> son verídicos
                    </span>
                </label>
            </div>

            {/* Submit Button Institucional */}
            <div className="pt-2">
                <button 
                    onClick={handleSubmit} 
                    disabled={submitting}
                    className="w-full bg-red-700 hover:bg-black disabled:bg-gray-400 text-white font-black py-4 px-8 rounded-2xl shadow-[0_10px_0_rgb(153,27,27)] hover:shadow-none translate-y-[-10px] active:translate-y-0 transition-all flex items-center justify-center gap-3 text-lg uppercase tracking-wider group"
                >
                    {submitting ? (
                        <>
                            <Loader className="w-6 h-6 animate-spin" />
                            GUARDANDO...
                        </>
                    ) : (
                        <>
                            <Send className="w-6 h-6 text-yellow-400 group-hover:translate-x-1 group-hover:-translate-y-1 transition-transform" />
                            REGISTRAR MILITANTE
                        </>
                    )}
                </button>
            </div>
        </div>
    );
}
