import test from 'node:test';
import assert from 'node:assert';
import http from 'node:http';

test('basic http server responds', async (t) => {
  const serverModule = await import('../../src/server.js');
  assert.ok(serverModule);

  const res = await new Promise((resolve, reject) => {
    const req = http.request({ hostname: '127.0.0.1', port: process.env.PORT || 3000, path: '/healthz', method: 'GET' }, resolve);
    req.on('error', reject);
    req.end();
  });

  assert.equal(res.statusCode, 200);
});
