// Unified Types and Configuration for Jach'a Oruro Militantes
// Simplified Version (CI, Photo, GPS only)

// export type CIExtension = 'OR' | 'LP' | 'CB' | 'SC' | 'PT' | 'TJ' | 'BE' | 'PA' | 'CH';

export interface Militant {
    id?: string;
    ci: string;
    foto_url?: string;
    // We send dummy values for these to avoid DB constraint errors, since they were removed from the form as requested:
    nombre?: string;
    apellido_paterno?: string;
    fecha_nacimiento?: string;
    estado?: string;
    cargo_interno?: any; // We store GPS here just as metadata string if map columns aren't ready
}

export interface RegistrationFormData {
    // Identity
    ci: string;
    password: string;

    // Consent and Compliance
    consentimiento: boolean;

    // Background GPS Location
    latitud: number | null;
    longitud: number | null;
}


export interface DelegateSession {
    id: string;
    ci: string;
    nombre: string;
    apellido_paterno: string;
    apellido_materno?: string;
    mesa_id: number | null;
    recinto_id: number | null;
    cargo_interno: string | null;
    recinto_nombre?: string;
    mesa_numero?: string;
    municipio?: string;
    localidad?: string;
    distrito?: string;
}

// export const CI_EXTENSIONS: CIExtension[] = ['OR', 'LP', 'CB', 'SC', 'PT', 'TJ', 'BE', 'PA', 'CH'];
