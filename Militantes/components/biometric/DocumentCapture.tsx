'use client';

import React, { useRef, useState, useEffect } from 'react';
import { Camera, RefreshCw, Check, Image as ImageIcon, FileText } from 'lucide-react';
import { compressImage } from '@/lib/image-utils';

interface DocumentCaptureProps {
    onPhotoCapture: (file: File, dataURL: string) => void;
    existingPhoto?: string;
    label?: string;
}

export default function DocumentCapture({ onPhotoCapture, existingPhoto, label = "Documento / Acta" }: DocumentCaptureProps) {
    const [photo, setPhoto] = useState<string | null>(existingPhoto || null);
    const fileInputRef = useRef<HTMLInputElement>(null);

    const handleFileChange = async (e: React.ChangeEvent<HTMLInputElement>) => {
        const file = e.target.files?.[0];
        if (file) {
            try {
                // Para documentos/actas permitimos un poco más de resolución
                const compressedFile = await compressImage(file, 1280, 1280, 0.7);
                
                const reader = new FileReader();
                reader.onload = (event) => {
                    const dataURL = event.target?.result as string;
                    setPhoto(dataURL);
                    onPhotoCapture(compressedFile, dataURL);
                };
                reader.readAsDataURL(compressedFile);
            } catch (err) {
                console.error('Error al comprimir documento:', err);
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
        <div className="border border-gray-200 rounded-[1.5rem] p-3 bg-white shadow-sm transition-all hover:border-yellow-200">
            <label className="block text-[10px] font-black text-gray-400 mb-3 uppercase tracking-widest text-center">
                {label}
            </label>

            <div className="flex flex-col items-center">
                {!photo ? (
                    <button
                        type="button"
                        onClick={triggerUpload}
                        className="group relative flex flex-col items-center gap-3 p-6 bg-yellow-50 hover:bg-yellow-100 rounded-[2rem] border-2 border-dashed border-yellow-200 transition-all w-full max-w-sm"
                    >
                        <div className="bg-yellow-500 p-4 rounded-[1.5rem] shadow-lg group-hover:scale-110 group-hover:-rotate-3 transition-transform">
                            <FileText className="w-8 h-8 text-white" />
                        </div>
                        <div className="text-center">
                            <span className="block text-md font-black text-yellow-900 uppercase tracking-tighter">Fotografiar Acta</span>
                            <span className="text-[9px] font-bold text-yellow-600 uppercase opacity-60">Use la cámara trasera</span>
                        </div>
                    </button>
                ) : (
                    <div className="text-center animate-in fade-in slide-in-from-bottom-4 duration-500">
                        <div className="relative inline-block w-full max-w-[300px]">
                             <img
                                src={photo}
                                alt="Documento capturado"
                                className="w-full aspect-auto mx-auto rounded-xl border-2 border-green-500 shadow-xl mb-3"
                            />
                            <div className="absolute -top-3 -right-3 bg-green-500 text-white p-1.5 rounded-full shadow-lg">
                                <Check className="w-5 h-5" />
                            </div>
                        </div>
                       
                        <div className="flex gap-4 justify-center mt-2">
                            <button
                                type="button"
                                onClick={retake}
                                className="flex items-center gap-2 text-yellow-700 hover:text-black font-black text-xs uppercase tracking-wider transition-colors"
                            >
                                <RefreshCw className="w-4 h-4" />
                                Cambiar foto
                            </button>
                        </div>
                    </div>
                )}
            </div>

            {/* Hidden Input with 'capture' attribute for rear camera */}
            <input
                type="file"
                ref={fileInputRef}
                className="hidden"
                accept="image/*"
                capture="environment"
                onChange={handleFileChange}
            />
        </div>
    );
}
