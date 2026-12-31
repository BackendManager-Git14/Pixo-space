import type { NextFunction, Request, Response } from 'express';
import {
  getRequestId,
  REQUEST_ID_HEADER,
  requestIdMiddleware,
  resolveRequestId,
} from './request-id.middleware.js';

const UUID_V4_REGEX = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

describe('requestIdMiddleware', () => {
  it('accepts a valid bounded client-supplied request ID', () => {
    expect(resolveRequestId('req_client-01.test')).toBe('req_client-01.test');
  });

  it('replaces missing, array, oversized, or unsafe client request IDs with a UUID v4', () => {
    expect(resolveRequestId(undefined)).toMatch(UUID_V4_REGEX);
    expect(resolveRequestId('')).toMatch(UUID_V4_REGEX);
    expect(resolveRequestId(['a', 'b'])).toMatch(UUID_V4_REGEX);
    expect(resolveRequestId('bad id with spaces')).toMatch(UUID_V4_REGEX);
    expect(resolveRequestId('bad\r\nheader')).toMatch(UUID_V4_REGEX);
    expect(resolveRequestId('a'.repeat(129))).toMatch(UUID_V4_REGEX);
  });

  it('attaches requestId to the request and echoes x-request-id on the response', () => {
    const headers: Record<string, string> = {};
    const req = { headers: { [REQUEST_ID_HEADER]: 'trace-123' } } as unknown as Request;
    const res = {
      setHeader: (name: string, value: string) => {
        headers[name] = value;
      },
    } as unknown as Response;
    let nextCalled = false;
    const next: NextFunction = () => {
      nextCalled = true;
    };

    requestIdMiddleware(req, res, next);

    expect(nextCalled).toBe(true);
    expect(getRequestId(req)).toBe('trace-123');
    expect(headers[REQUEST_ID_HEADER]).toBe('trace-123');
  });

  it('generates and sets x-request-id when client sends an invalid header', () => {
    const headers: Record<string, string> = {};
    const req = { headers: { [REQUEST_ID_HEADER]: 'invalid/slash?query' } } as unknown as Request;
    const res = {
      setHeader: (name: string, value: string) => {
        headers[name] = value;
      },
    } as unknown as Response;

    requestIdMiddleware(req, res, () => undefined);

    const assigned = getRequestId(req);
    expect(assigned).toMatch(UUID_V4_REGEX);
    expect(headers[REQUEST_ID_HEADER]).toBe(assigned);
  });
});
