import type { AddressInfo } from 'node:net';
import type { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { AppModule } from './app.module.js';
import { configureApp } from './app.setup.js';
import { REQUEST_ID_HEADER } from './common/middleware/request-id.middleware.js';

const UUID_V4_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

describe('API bootstrap & WP4 alignment', () => {
  let app: INestApplication;
  let baseUrl: string;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app, 'http://localhost:5173');
    await app.listen(0, '127.0.0.1');

    const address = app.getHttpServer().address() as AddressInfo;
    baseUrl = `http://127.0.0.1:${address.port}`;
  });

  afterAll(async () => {
    await app?.close();
  });

  it('serves direct JSON responses under /api/v1 and keeps /docs accessible', async () => {
    const rootRes = await fetch(`${baseUrl}/api/v1`);
    expect(rootRes.status).toBe(200);
    expect(rootRes.headers.get(REQUEST_ID_HEADER)).toMatch(UUID_V4_REGEX);
    const rootBody = (await rootRes.json()) as Record<string, unknown>;
    expect(rootBody).toEqual({
      name: 'PIXO API',
      status: 'ok',
      docs: '/docs',
    });
    expect(rootBody).not.toHaveProperty('data');

    const healthRes = await fetch(`${baseUrl}/api/v1/health`);
    expect(healthRes.status).toBe(200);
    const healthBody = (await healthRes.json()) as Record<string, unknown>;
    expect(healthBody.status).toBe('ok');
    expect(healthBody.service).toBe('pixo-api');

    const docsRes = await fetch(`${baseUrl}/docs/`);
    expect(docsRes.status).toBe(200);

    const openApiRes = await fetch(`${baseUrl}/docs-json`);
    expect(openApiRes.status).toBe(200);
    const openApi = (await openApiRes.json()) as { paths?: Record<string, unknown> };
    expect(openApi.paths).toHaveProperty('/api/v1');
    expect(openApi.paths).toHaveProperty('/api/v1/health');
  });

  it('returns 404 for unprefixed /health without leaking query strings', async () => {
    const res = await fetch(`${baseUrl}/health?token=should-not-leak`, {
      headers: { [REQUEST_ID_HEADER]: 'client-trace-unprefixed' },
    });
    expect(res.status).toBe(404);
    expect(res.headers.get(REQUEST_ID_HEADER)).toBe('client-trace-unprefixed');
    expect(await res.text()).not.toContain('should-not-leak');
  });

  it('returns 404 standardized JSON error with requestId and stripped query string under /api/v1', async () => {
    const res = await fetch(`${baseUrl}/api/v1/missing?token=should-not-leak`, {
      headers: { [REQUEST_ID_HEADER]: 'client-trace-42' },
    });
    expect(res.status).toBe(404);
    expect(res.headers.get(REQUEST_ID_HEADER)).toBe('client-trace-42');

    const body = (await res.json()) as {
      success: boolean;
      error: { code: string; path: string; requestId?: string };
    };
    expect(body.success).toBe(false);
    expect(body.error.code).toBe('NOT_FOUND');
    expect(body.error.path).toBe('/api/v1/missing');
    expect(body.error.requestId).toBe('client-trace-42');
    expect(JSON.stringify(body)).not.toContain('should-not-leak');
  });

  it('replaces invalid client-supplied x-request-id with a fresh UUID v4', async () => {
    const res = await fetch(`${baseUrl}/api/v1/health`, {
      headers: { [REQUEST_ID_HEADER]: 'invalid value with spaces' },
    });
    expect(res.status).toBe(200);
    expect(res.headers.get(REQUEST_ID_HEADER)).toMatch(UUID_V4_REGEX);
  });
});
