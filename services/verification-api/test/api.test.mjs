import request from 'supertest';
import { app } from '../src/index.js';

describe('verification-api', () => {
  it('health endpoint returns ok', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
  });

  it('generates certificate PDF and verifies hash', async () => {
    const log = {
      target: 'test.bin',
      algorithm: 'nist-clear',
      mode: 'dry-run',
      bytes_written: 10,
      started_at: new Date().toISOString(),
      finished_at: new Date().toISOString(),
      status: 'success',
    };
    const res = await request(app).post('/certificate/pdf').send(log);
    expect(res.status).toBe(200);
    expect(res.headers['content-type']).toMatch(/application\/pdf/);
    const hash = res.headers['x-certificate-hash'];
    expect(hash).toMatch(/^[a-f0-9]{64}$/);

    const verify = await request(app).post('/verify').send({ certificateHash: hash });
    expect(verify.status).toBe(200);
    expect(verify.body.verified).toBe(true);
  });
});
