// Pruebas unitarias de la funcion HTTP, sin dependencias externas.
// Se ejecutan con: node test.js (sale con codigo 1 si alguna falla)
const assert = require('node:assert/strict');
const functionHandler = require('./index.js');

function createContext() {
    return { log: () => {}, res: null };
}

async function invoke(req) {
    const context = createContext();
    await functionHandler(context, req);
    return { res: context.res, body: JSON.parse(context.res.body) };
}

const tests = [
    ['GET sin parametros devuelve el mensaje de ayuda', async () => {
        const { res, body } = await invoke({ method: 'GET', query: {}, body: null });
        assert.equal(res.status, 200);
        assert.equal(res.headers['Content-Type'], 'application/json');
        assert.match(body.message, /Provide a 'name' parameter/);
        assert.equal(body.method, 'GET');
        assert.ok(!Number.isNaN(Date.parse(body.timestamp)), 'timestamp debe ser una fecha ISO');
    }],
    ['GET con name en la query devuelve ese id', async () => {
        const { res, body } = await invoke({ method: 'GET', query: { name: 'Azure' }, body: null });
        assert.equal(res.status, 200);
        assert.equal(body.id, 'Azure');
        assert.equal(body.method, 'GET');
        assert.equal(body.message, undefined);
    }],
    ['POST con name en el body devuelve ese id', async () => {
        const { res, body } = await invoke({ method: 'POST', query: {}, body: { name: 'Terraform' } });
        assert.equal(res.status, 200);
        assert.equal(body.id, 'Terraform');
        assert.equal(body.method, 'POST');
    }],
    ['La query tiene prioridad sobre el body', async () => {
        const { body } = await invoke({ method: 'POST', query: { name: 'query' }, body: { name: 'body' } });
        assert.equal(body.id, 'query');
    }],
];

(async () => {
    let failed = 0;
    for (const [name, test] of tests) {
        try {
            await test();
            console.log(`ok - ${name}`);
        } catch (err) {
            failed++;
            console.error(`FAIL - ${name}\n  ${err.message}`);
        }
    }
    console.log(`\n${tests.length - failed}/${tests.length} pruebas pasaron`);
    process.exit(failed ? 1 : 0);
})();
