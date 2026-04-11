'use client';

import React, { useRef, useState, useEffect } from 'react';
import { Camera, RefreshCw, Check, Image as ImageIcon, UserCheck, ShieldCheck } from 'lucide-react';
import { compressImage } from '@/lib/image-utils';

interface CameraCaptureProps {
    onPhotoCapture: (file: File, dataURL: string) => void;
    existingPhoto?: string;
}

export default function CameraCapture({ onPhotoCapture, existingPhoto }: CameraCaptureProps) {
    const [photo, setPhoto] = useState<string | null>(existingPhoto || null);
    const fileInputRef = useRef<HTMLInputElement>(null);

    const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
        const file = e.target.files?.[0];
        if (file) {
            try {
                // Comprimir imagen antes de procesar
                const compressedFile = await compressImage(file, 800, 800, 0.75);
                
                const reader = new FileReader();
                reader.onload = (event) => {
                    const dataURL = event.target?.result as string;
                    setPhoto(dataURL);
                    onPhotoCapture(compressedFile, dataURL);
                };
                reader.readAsDataURL(compressedFile);
            } catch (err) {
                console.error('Error al comprimir foto:', err);
                // Fallback a original si falla
                const reader = new FileReader();
                reader.onload = (event) => {
                    const dataURL = event.target?.result as string;
                    setPhoto(dataURL);
                    onPhotoCapture(file, dataURL);
                };
                reader.readAsDataURL(file);
            }
        }
    };

    const triggerUpload = () => {
        fileInputRef.current?.click();
    };

    const retake = () => {
        setPhoto(null);
        setTimeout(() => triggerUpload(), 100);
    };

    return (
        <div className="border border-gray-200 rounded-[2rem] p-4 bg-white shadow-sm transition-all hover:border-red-200">
            <label className="block text-[10px] font-black text-gray-400 mb-4 uppercase tracking-[0.2em] text-center">
                Registro Biométrico Facial
            </label>

            <div className="flex flex-col items-center">
                {!photo ? (
                    <div className="w-full max-w-sm space-y-3">
                        <div className="bg-red-600 text-white text-[9px] font-black py-2 rounded-t-3xl text-center uppercase tracking-[0.2em] animate-pulse">
                            ⚠️ Bloqueo Frontal Activado ⚠️
                        </div>
                        <button
                            type="button"
                            onClick={triggerUpload}
                            className="group relative flex flex-col items-center gap-4 p-8 bg-white hover:bg-red-50 rounded-b-[2.5rem] border-2 border-red-600 shadow-xl transition-all w-full"
                        >
                            <div className="relative">
                                <div className="bg-red-700 p-6 rounded-full shadow-2xl group-hover:scale-110 transition-transform">
                                    <UserCheck className="w-12 h-12 text-white" />
                                </div>
                                <div className="absolute -top-2 -right-2 bg-yellow-400 p-1.5 rounded-full border-2 border-white">
                                    <ShieldCheck className="w-4 h-4 text-red-700" />
                                </div>
                            </div>
                            <div className="text-center">
                                <span className="block text-2xl font-black text-gray-900 uppercase tracking-tighter">Selfie de Registro</span>
                                <span className="text-[10px] font-bold text-red-600 uppercase mt-2 block border-t border-red-100 pt-2">
                                    El sistema rechazará capturas traseras
                                </span>
                            </div>
                        </button>
                    </div>
                ) : (
                    <div className="text-center animate-in fade-in zoom-in-95 duration-500">
                        <div className="relative inline-block">
                             <img
                                src={photo}
                                alt="Foto capturada"
                                className="max-w-[240px] w-full aspect-square object-cover mx-auto rounded-[3rem] border-4 border-green-500 shadow-2xl mb-4"
                            />
                            <div className="absolute -bottom-2 right-4 bg-green-500 text-white p-2 rounded-full shadow-lg">
                                <Check className="w-6 h-6" />
                            </div>
                        </div>
                       
                        <div className="flex gap-4 justify-center mt-2">
                             <div className="bg-green-50 px-4 py-2 rounded-full border border-green-100">
                                <span className="text-green-700 text-xs font-black uppercase tracking-tighter flex items-center gap-2">
                                     Verificado
                                </span>
                             </div>
                            <button
                                type="button"
                                onClick={retake}
                                className="flex items-center gap-2 text-red-700 hover:text-black font-black text-xs uppercase tracking-tight transition-colors"
                            >
                                <RefreshCw className="w-4 h-4" />
                                Repetir captura
                            </button>
                        </div>
                    </div>
                )}
            </div>

            {/* Hidden Input with 'capture' attribute for mobile experience */}
            <input
                type="file"
                ref={fileInputRef}
                className="hidden"
                accept="image/*"
                capture="user"
                onChange={handleFileChange}
            />
        </div>
    );
}
