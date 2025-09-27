import http from 'node:http';

const PORT = process.env.PORT || 3000;
const APP_NAME = process.env.APP_NAME || 'izipay-finops-app';
const COST_CENTER = process.env.COST_CENTER || 'unset';
const ENVIRONMENT = process.env.ENVIRONMENT || 'dev';

const server = http.createServer((req, res) => {
  if (req.url === '/healthz') {
    res.writeHead(200, {'Content-Type': 'application/json'});
    res.end(JSON.stringify({status: 'ok'}));
    return;
  }
  if (req.url === '/config') {
    res.writeHead(200, {'Content-Type': 'application/json'});
    res.end(JSON.stringify({app: APP_NAME, costCenter: COST_CENTER, env: ENVIRONMENT}));
    return;
  }
  res.writeHead(200, {'Content-Type': 'text/plain'});
  res.end(`Hello from ${APP_NAME}!`);
});

server.listen(PORT, () => {
  console.log(`[startup] ${APP_NAME} listening on :${PORT} (${ENVIRONMENT}, costCenter=${COST_CENTER})`);
});
