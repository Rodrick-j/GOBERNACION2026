import XLSX from 'xlsx';

const files = ['../recintos_capital_oruro.xlsx', '../computo_delegados_jefes_1.0.xlsx'];

files.forEach(filePath => {
    try {
        const workbook = XLSX.readFile(filePath);
        console.log(`\n=== INSPECTING: ${filePath} ===`);
        
        workbook.SheetNames.forEach(sheetName => {
            const sheet = workbook.Sheets[sheetName];
            const data = XLSX.utils.sheet_to_json(sheet);
            console.log(`Sheet: ${sheetName}, Count: ${data.length}`);
            
            if (data.length >= 110 && data.length <= 120) {
                console.log('--- DATA DETECTED (Likely the 114 recintos) ---');
                const distribution = {};
                data.forEach(row => {
                    const distrito = row.DISTRITO || row.Distrito || 'SIN DISTRITO';
                    const recinto = row.RECINTO || row.Recinto || 'SIN NOMBRE';
                    if (!distribution[distrito]) distribution[distrito] = [];
                    distribution[distrito].push(recinto);
                });
                console.log(JSON.stringify(distribution, null, 2));
            }
        });
    } catch (err) {
        // console.error(`Err: ${err.message}`);
    }
});
