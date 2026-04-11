'use client';

import React, { useState, useEffect } from 'react';
import { Fingerprint, Check } from 'lucide-react';

interface FingerprintSimulatorProps {
    onScanComplete: () => void;
    isScanned: boolean;
}

export default function FingerprintSimulator({ onScanComplete, isScanned }: FingerprintSimulatorProps) {
    const [isScanning, setIsScanning] = useState(false);
    const [progress, setProgress] = useState(0);

    const startScan = () => {
        setIsScanning(true);
        setProgress(0);

        const interval = setInterval(() => {
            setProgress((prev) => {
                if (prev >= 100) {
                    clearInterval(interval);
                    setIsScanning(false);
                    onScanComplete();
                    return 100;
                }
                return prev + 10;
            });
        }, 200);
    };

    return (
        <div className="border-2 border-gray-300 rounded-lg p-6 bg-white">
            <label className="block font-semibold text-brand-gray mb-4">
                Escaneo de Huella Digital
            </label>

            <div className="flex flex-col items-center">
                {/* Fingerprint Visual */}
                <div className="relative w-48 h-48 mb-4">
                    <div className={`absolute inset-0 flex items-center justify-center ${isScanned ? 'opacity-50' : 'opacity-100'
                        }`}>
                        <Fingerprint className="w-full h-full text-brand-gray" />
                    </div>

                    {/* Scanning Laser Effect */}
                    {isScanning && (
                        <div className="absolute inset-0 overflow-hidden">
                            <div
                                className="fingerprint-scanner w-full h-1 bg-primary opacity-70"
                                style={{ boxShadow: '0 0 10px #E60000' }}
                            />
                        </div>
                    )}

                    {/* Success Checkmark */}
                    {isScanned && (
                        <div className="absolute inset-0 flex items-center justify-center">
                            <div className="bg-green-500 rounded-full p-4">
                                <Check className="w-16 h-16 text-white" />
                            </div>
                        </div>
                    )}
                </div>

                {/* Progress Bar */}
                {isScanning && (
                    <div className="w-full bg-gray-200 rounded-full h-2 mb-4">
                        <div
                            className="bg-primary h-2 rounded-full transition-all duration-200"
                            style={{ width: `${progress}%` }}
                        />
                    </div>
                )}

                {/* Scan Button or Status */}
                {!isScanned ? (
                    <button
                        type="button"
                        onClick={startScan}
                        disabled={isScanning}
                        className="bg-primary hover:bg-red-700 text-white font-bold py-3 px-6 rounded-lg disabled:opacity-50 transition-all"
                    >
                        {isScanning ? 'Escaneando...' : 'Iniciar Escaneo'}
                    </button>
                ) : (
                    <div className="text-green-600 font-semibold flex items-center gap-2">
                        <Check className="w-5 h-5" />
                        Huella Capturada
                    </div>
                )}
            </div>
        </div>
    );
}
