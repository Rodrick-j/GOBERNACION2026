import XLSX from 'xlsx';

const files = ['../computo_delegados_jefes_1.0.xlsx', '../recintos_capital_oruro.xlsx', '../recintos_por_distrito_5.xlsx'];

files.forEach(filePath => {
    try {
        const workbook = XLSX.readFile(filePath);
        console.log(`\n=== FILE: ${filePath} ===`);
        console.log('Sheets:', workbook.SheetNames);
        
        workbook.SheetNames.forEach(sheetName => {
            const sheet = workbook.Sheets[sheetName];
            const data = XLSX.utils.sheet_to_json(sheet, { header: 1 });
            console.log(`Sheet: ${sheetName}, Rows: ${data.length}`);
            if (data.length > 0) {
                console.log('First 5 rows:', JSON.stringify(data.slice(0, 5), null, 2));
            }
        });
    } catch (err) {
        console.error(`Error reading ${filePath}: ${err.message}`);
    }
});
