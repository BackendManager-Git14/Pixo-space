import { type ArgumentsHost, BadRequestException, Logger } from '@nestjs/common';
import type { Request, Response } from 'express';
import {
  HttpExceptionFilter,
  type StandardizedErrorPayload,
  stripQueryString,
} from './http-exception.filter.js';

function createHost(req: Partial<Request> & { requestId?: string }) {
  let capturedStatus = 0;
  let capturedBody: StandardizedErrorPayload | undefined;

  const res = {
    status: (code: number) => {
      capturedStatus = code;
      return res;
    },
    json: (body: StandardizedErrorPayload) => {
      capturedBody = body;
      return res;
    },
  } as unknown as Response;

  const host = {
    switchToHttp: () => ({
      getRequest: () => req,
      getResponse: () => res,
    }),
  } as unknown as ArgumentsHost;

  return {
    host,
    getStatus: () => capturedStatus,
    getBody: () => capturedBody,
  };
}

describe('HttpExceptionFilter', () => {
  it('strips query strings and fragments from URLs', () => {
    expect(stripQueryString('/api/v1/auth/verify?token=secret123#frag')).toBe(
      '/api/v1/auth/verify',
    );
    expect(stripQueryString('/api/v1/health')).toBe('/api/v1/health');
    expect(stripQueryString(undefined)).toBe('/');
  });

  it('returns standardized payload with requestId and stripped path for HttpException', () => {
    const filter = new HttpExceptionFilter();
    const { host, getStatus, getBody } = createHost({
      method: 'POST',
      originalUrl: '/api/v1/auth/login?debug=secret',
      url: '/api/v1/auth/login?debug=secret',
      requestId: 'req-abc-123',
    });

    filter.catch(new BadRequestException(['email must be an email']), host);

    expect(getStatus()).toBe(400);
    const body = getBody();
    expect(body?.success).toBe(false);
    expect(body?.error.code).toBe('BAD_REQUEST');
    expect(body?.error.message).toEqual(['email must be an email']);
    expect(body?.error.path).toBe('/api/v1/auth/login');
    expect(body?.error.requestId).toBe('req-abc-123');
    expect(typeof body?.error.timestamp).toBe('string');
  });

  it('redacts query strings, raw exception messages, and stack traces on unexpected errors', () => {
    const logged: string[] = [];
    const originalError = Logger.prototype.error;
    Logger.prototype.error = ((...args: unknown[]) => {
      logged.push(args.map(String).join(' '));
    }) as typeof Logger.prototype.error;

    try {
      const filter = new HttpExceptionFilter();
      const secretToken = 'raw-secret-token-value';
      const secretDbMsg = 'postgresql://user:supersecret@localhost:5432/pixo';
      const { host, getStatus, getBody } = createHost({
        method: 'GET',
        originalUrl: `/api/v1/auth/verify?token=${secretToken}`,
        url: `/api/v1/auth/verify?token=${secretToken}`,
        requestId: 'req-err-500',
      });

      filter.catch(new Error(`Crash connecting to ${secretDbMsg}`), host);

      expect(getStatus()).toBe(500);
      const body = getBody();
      expect(body?.success).toBe(false);
      expect(body?.error.code).toBe('INTERNAL_SERVER_ERROR');
      expect(body?.error.message).toBe('An unexpected error occurred.');
      expect(body?.error.path).toBe('/api/v1/auth/verify');
      expect(body?.error.requestId).toBe('req-err-500');

      const serializedBody = JSON.stringify(body);
      expect(serializedBody).not.toContain(secretToken);
      expect(serializedBody).not.toContain(secretDbMsg);
      expect(serializedBody).not.toContain('stack');

      const logOutput = logged.join(' ');
      expect(logOutput).toContain('Error');
      expect(logOutput).toContain('/api/v1/auth/verify');
      expect(logOutput).toContain('req-err-500');
      expect(logOutput).not.toContain(secretToken);
      expect(logOutput).not.toContain(secretDbMsg);
    } finally {
      Logger.prototype.error = originalError;
    }
  });
});
