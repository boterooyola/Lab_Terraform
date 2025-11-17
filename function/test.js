// Script simple para probar la función localmente
const functionHandler = require('./index.js');

// Simular contexto de Azure Functions
const context = {
    log: (msg) => console.log('[LOG]', msg),
    res: null
};

// Función de prueba
async function runTests() {
    console.log('=== Iniciando pruebas locales ===\n');

    // Test 1: GET sin parámetros
    console.log('Test 1: GET sin parámetros');
    const req1 = {
        method: 'GET',
        query: {},
        body: null
    };
    await functionHandler(context, req1);
    console.log('Response:', JSON.stringify(context.res, null, 2));
    console.log('');

    // Test 2: GET con parámetro name
    console.log('Test 2: GET con parámetro name');
    const req2 = {
        method: 'GET',
        query: { name: 'Azure' },
        body: null
    };
    await functionHandler(context, req2);
    console.log('Response:', JSON.stringify(context.res, null, 2));
    console.log('');

    // Test 3: POST con body
    console.log('Test 3: POST con body JSON');
    const req3 = {
        method: 'POST',
        query: {},
        body: { name: 'Terraform' }
    };
    await functionHandler(context, req3);
    console.log('Response:', JSON.stringify(context.res, null, 2));
    console.log('');

    console.log('=== Pruebas completadas ===');
}

runTests().catch(err => {
    console.error('Error en las pruebas:', err);
    process.exit(1);
});
