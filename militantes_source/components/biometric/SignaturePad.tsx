'use client';

import React, { useRef, useEffect, useState } from 'react';
import SignaturePad from 'signature_pad';
import Button from '../ui/Button';
import { Eraser } from 'lucide-react';

interface SignaturePadComponentProps {
    onSignatureChange: (dataURL: string) => void;
    value?: string;
}

export default function SignaturePadComponent({ onSignatureChange, value }: SignaturePadComponentProps) {
    const canvasRef = useRef<HTMLCanvasElement>(null);
    const [signaturePad, setSignaturePad] = useState<SignaturePad | null>(null);

    useEffect(() => {
        if (canvasRef.current) {
            const canvas = canvasRef.current;
            canvas.width = canvas.offsetWidth;
            canvas.height = canvas.offsetHeight;

            const pad = new SignaturePad(canvas, {
                backgroundColor: 'rgb(255, 255, 255)',
                penColor: 'rgb(0, 0, 0)',
            });

            pad.addEventListener('endStroke', () => {
                onSignatureChange(pad.toDataURL());
            });

            setSignaturePad(pad);

            if (value) {
                pad.fromDataURL(value);
            }
        }
    }, []);

    const clearSignature = () => {
        if (signaturePad) {
            signaturePad.clear();
            onSignatureChange('');
        }
    };

    return (
        <div className="border-2 border-gray-300 rounded-lg p-4 bg-white">
            <div className="flex justify-between items-center mb-2">
                <label className="font-semibold text-brand-gray">Firma Digital</label>
                <button
                    type="button"
                    onClick={clearSignature}
                    className="text-sm text-primary hover:text-red-700 flex items-center gap-1"
                >
                    <Eraser className="w-4 h-4" />
                    Limpiar
                </button>
            </div>
            <canvas
                ref={canvasRef}
                className="w-full border border-gray-200 rounded cursor-crosshair"
                style={{ height: '200px' }}
            />
            <p className="text-xs text-gray-500 mt-2">
                Firma con tu dedo o mouse en el área de arriba
            </p>
        </div>
    );
}
