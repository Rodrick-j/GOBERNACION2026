import XLSX from 'xlsx';

const filePath = '../recintos_por_distrito_5.xlsx';
try {
    const workbook = XLSX.readFile(filePath);
    const sheet = workbook.Sheets['Sheet1'];
    const rows = XLSX.utils.sheet_to_json(sheet, { header: 1 });
    
    console.log('--- FIRST 20 ROWS ---');
    rows.slice(0, 20).forEach((row, i) => {
        console.log(`${i}: ${JSON.stringify(row)}`);
    });
} catch (err) {
    console.error('ERROR:', err.message);
    process.exit(1);
}
