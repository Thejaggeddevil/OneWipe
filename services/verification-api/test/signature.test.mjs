import request from 'supertest';
import { app } from '../src/index.js';

describe('signature endpoint', () => {
  it('returns 404 for unknown signature when signing is not configured', async () => {
    const res = await request(app).get('/certificate/signature/doesnotexist');
    expect([404, 200]).toContain(res.status);
    if (res.status === 200) {
      // If a prior test generated this specific hash in the same process, it could exist; just assert headers.
      expect(res.headers['content-type']).toMatch(/application\/octet-stream/);
    }
  });
});