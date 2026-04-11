import XLSX from 'xlsx';

const filePath = '../computo_delegados_jefes_1.0.xlsx';
try {
    const workbook = XLSX.readFile(filePath);
    const districts = ['D-1', 'D-2', 'D-3', 'D-4', 'D-5'];
    const distribution = {};

    districts.forEach(d => {
        const sheet = workbook.Sheets[d];
        if (sheet) {
            const data = XLSX.utils.sheet_to_json(sheet, { header: 1 });
            const hIdx = data.findIndex(row => row && row.some(c => c && String(c).toUpperCase().includes('RECINTO')));
            if (hIdx !== -1) {
                const recintoIdx = data[hIdx].findIndex(c => c && String(c).toUpperCase().includes('RECINTO'));
                const recintos = new Set();
                data.slice(hIdx + 1).forEach(row => {
                    const rec = row[recintoIdx];
                    if (rec && String(rec).trim()) {
                        recintos.add(String(rec).trim().toUpperCase());
                    }
                });
                distribution[d] = [...recintos].sort();
            }
        }
    });

    console.log(JSON.stringify(distribution, null, 2));
} catch (err) {
    console.error('ERROR:', err.message);
}
