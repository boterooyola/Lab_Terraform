module.exports = async function (context, req) {
    context.log('HTTP trigger function initiated.');

    const requestMethod = req.method;
    const name = req.query.name || (req.body && req.body.name);
    
    let response;

    if (!name) {
        response = {
            status: 200,
            headers: { 
                'Content-Type': 'application/json' 
            },
            body: JSON.stringify({
                message: "Function executed successfully. Provide a 'name' parameter in the query string or request body.",
                method: requestMethod,
                timestamp: new Date().toISOString()
            })
        };
    } else {
        response = {
            status: 200,
            headers: { 
                'Content-Type': 'application/json' 
            },
            body: JSON.stringify({
                id: name,
                method: requestMethod,
                timestamp: new Date().toISOString()
            })
        };
    }

    context.res = response;
};
