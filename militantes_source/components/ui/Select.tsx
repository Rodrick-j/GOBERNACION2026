import React from 'react';

interface SelectProps extends React.SelectHTMLAttributes<HTMLSelectElement> {
    label: string;
    options: { value: string; label: string }[];
    error?: string;
}

export default function Select({
    label,
    options,
    error,
    className = '',
    ...props
}: SelectProps) {
    return (
        <div className="mb-4">
            <label className="block text-brand-gray font-semibold mb-2">
                {label}
                {props.required && <span className="text-primary ml-1">*</span>}
            </label>
            <select
                className={`w-full px-4 py-3 border-2 rounded-lg focus:outline-none focus:border-primary transition-colors bg-white ${error ? 'border-red-500' : 'border-gray-300'
                    } ${className}`}
                {...props}
            >
                <option value="">Seleccionar...</option>
                {options.map((option) => (
                    <option key={option.value} value={option.value}>
                        {option.label}
                    </option>
                ))}
            </select>
            {error && (
                <p className="text-red-500 text-sm mt-1">{error}</p>
            )}
        </div>
    );
}
