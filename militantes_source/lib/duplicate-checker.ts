import { supabase } from './supabase';

export async function checkDuplicateCI(ci: string, extension: string): Promise<boolean> {
    try {
        const { data, error } = await supabase
            .from('militantes')
            .select('id')
            .eq('ci', ci)
            .single();

        if (error && error.code === 'PGRST116') {
            // No record found, which is what we want for a non-duplicate
            return false;
        }

        if (error) {
            console.error('Error checking duplicate CI:', error);
            return false;
        }

        return !!data;
    } catch (error) {
        console.error('Error checking duplicate CI:', error);
        return false;
    }
}

export async function getMilitantByCI(ci: string, extension: string) {
    try {
        const { data, error } = await supabase
            .from('militantes')
            .select('*')
            .eq('ci', ci)
            .single();

        if (error && error.code === 'PGRST116') {
            return null;
        }

        if (error) {
            console.error('Error getting militant:', error);
            return null;
        }

        return data;
    } catch (error) {
        console.error('Error getting militant:', error);
        return null;
    }
}
