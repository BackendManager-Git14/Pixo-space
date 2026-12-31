import { randomUUID } from 'node:crypto';
import type { NextFunction, Request, Response } from 'express';

export const REQUEST_ID_HEADER = 'x-request-id';
const SAFE_REQUEST_ID_PATTERN = /^[A-Za-z0-9._-]{1,128}$/;

export interface RequestWithId extends Request {
  requestId?: string;
}

/**
 * Accepts a bounded, safe client-supplied request ID; otherwise generates a fresh UUID v4.
 * Prevents arbitrary header injection, oversized values, or control characters in logs/headers.
 */
export function resolveRequestId(rawHeader: string | string[] | undefined): string {
  if (typeof rawHeader === 'string' && SAFE_REQUEST_ID_PATTERN.test(rawHeader)) {
    return rawHeader;
  }

  return randomUUID();
}

export function getRequestId(request: Request): string | undefined {
  const candidate = (request as RequestWithId).requestId;
  return typeof candidate === 'string' && candidate.length > 0 ? candidate : undefined;
}

export function requestIdMiddleware(req: Request, res: Response, next: NextFunction): void {
  const requestId = resolveRequestId(req.headers[REQUEST_ID_HEADER]);
  (req as RequestWithId).requestId = requestId;
  res.setHeader(REQUEST_ID_HEADER, requestId);
  next();
}
