import XLSX from 'xlsx';
import fs from 'fs';

const filePath = '../computo_delegados_jefes_1.0.xlsx';
try {
    const workbook = XLSX.readFile(filePath);
    const sheet = workbook.Sheets['RECINTOS MESAS '];
    const data = XLSX.utils.sheet_to_json(sheet);
    
    // Filter for Oruro (Capital)
    const capitalRecintos = data.filter(row => {
        const mun = String(row.MUNICIPIO || row.Municipio || '').toUpperCase();
        return mun.includes('ORURO') && !mun.includes('CARACOLLO') && !mun.includes('CHORO') && !mun.includes('SORACACHI');
    });

    const distribution = {};
    capitalRecintos.forEach(row => {
        const dist = row.DISTRITO || row.Distrito || 'SIN DISTRITO';
        const rec = String(row.RECINTO || row.Recinto).trim().toUpperCase();
        if (!distribution[dist]) distribution[dist] = new Set();
        distribution[dist].add(rec);
    });
    
    const finalDist = {};
    for (const d in distribution) {
        finalDist[d] = [...distribution[d]].sort();
    }
    
    fs.writeFileSync('final_dist.json', JSON.stringify(finalDist, null, 2));
    console.log('DONE');
} catch (err) {
    console.error('ERROR:', err.message);
}
