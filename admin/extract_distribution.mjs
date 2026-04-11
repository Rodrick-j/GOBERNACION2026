import XLSX from 'xlsx';

const filePath = '../computo_delegados_jefes_1.0.xlsx';
try {
    const workbook = XLSX.readFile(filePath);
    const sheet = workbook.Sheets['RECINTOS MESAS '];
    if (sheet) {
        const data = XLSX.utils.sheet_to_json(sheet);
        console.log(`Total rows in RECINTOS MESAS: ${data.length}`);
        
        // Filter for Oruro (Capital)
        const capitalRecintos = data.filter(row => {
            const mun = String(row.MUNICIPIO || row.Municipio || '').toUpperCase();
            return mun.includes('ORURO') && !mun.includes('CARACOLLO') && !mun.includes('CHORO') && !mun.includes('SORACACHI');
        });

        const uniqueRecintos = [...new Set(capitalRecintos.map(r => String(r.RECINTO || r.Recinto).trim().toUpperCase()))];
        console.log(`Unique Recintos in Capital: ${uniqueRecintos.length}`);
        
        if (uniqueRecintos.length > 0) {
            const distribution = {};
            capitalRecintos.forEach(row => {
                const dist = row.DISTRITO || row.Distrito || 'SIN DISTRITO';
                const rec = String(row.RECINTO || row.Recinto).trim().toUpperCase();
                if (!distribution[dist]) distribution[dist] = new Set();
                distribution[dist].add(rec);
            });
            
            const finalDist = {};
            for (const d in distribution) {
                finalDist[d] = [...distribution[d]];
            }
            console.log('DISTRIBUTION:');
            console.log(JSON.stringify(finalDist, null, 2));
        }
    }
} catch (err) {
    console.error('ERROR:', err.message);
}
