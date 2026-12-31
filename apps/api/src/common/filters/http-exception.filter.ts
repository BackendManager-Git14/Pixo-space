import {
  type ArgumentsHost,
  Catch,
  type ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import type { Request, Response } from 'express';
import { getRequestId } from '../middleware/request-id.middleware.js';

export interface StandardizedErrorPayload {
  success: false;
  error: {
    code: string;
    message: string | string[];
    path: string;
    requestId?: string;
    timestamp: string;
  };
}

/**
 * Removes query strings and URL fragments so sensitive parameters (e.g., tokens)
 * are never written to logs or echoed back in standardized error payloads.
 */
export function stripQueryString(rawUrl: string | undefined): string {
  if (!rawUrl) {
    return '/';
  }

  const queryIdx = rawUrl.indexOf('?');
  const hashIdx = rawUrl.indexOf('#');

  let end = rawUrl.length;
  if (queryIdx !== -1 && queryIdx < end) {
    end = queryIdx;
  }
  if (hashIdx !== -1 && hashIdx < end) {
    end = hashIdx;
  }

  const pathOnly = rawUrl.slice(0, end);
  return pathOnly.length > 0 ? pathOnly : '/';
}

@Catch()
export class HttpExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(HttpExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();
    const request = ctx.getRequest<Request>();

    const safePath = stripQueryString(request.originalUrl ?? request.url);
    const requestId = getRequestId(request);

    let status = HttpStatus.INTERNAL_SERVER_ERROR;
    let code = 'INTERNAL_SERVER_ERROR';
    let message: string | string[] = 'An unexpected error occurred.';

    if (exception instanceof HttpException) {
      status = exception.getStatus();
      code = HttpStatus[status] ?? 'HTTP_ERROR';
      const exceptionResponse = exception.getResponse();

      if (typeof exceptionResponse === 'string') {
        message = exceptionResponse;
      } else if (typeof exceptionResponse === 'object' && exceptionResponse !== null) {
        const body = exceptionResponse as Record<string, unknown>;
        if (typeof body.message === 'string' || Array.isArray(body.message)) {
          message = body.message as string | string[];
        }
        if (typeof body.error === 'string') {
          code = body.error.toUpperCase().replace(/\s+/g, '_');
        }
      }

      // NestJS default 404 messages ("Cannot GET /path?token=...") embed raw req.url.
      // Replace with the safe query-stripped path so sensitive parameters never echo back.
      if (
        status === HttpStatus.NOT_FOUND &&
        typeof message === 'string' &&
        /^Cannot\s+[A-Z]+\s+/.test(message)
      ) {
        message = `Cannot ${request.method} ${safePath}`;
      }
    } else {
      const errorName = exception instanceof Error ? exception.name : 'UnknownError';
      const reqIdPart = requestId ? ` [requestId=${requestId}]` : '';
      this.logger.error(
        `Unhandled exception (${errorName}) on ${request.method} ${safePath}${reqIdPart}`,
      );
    }

    const payload: StandardizedErrorPayload = {
      success: false,
      error: {
        code,
        message,
        path: safePath,
        ...(requestId ? { requestId } : {}),
        timestamp: new Date().toISOString(),
      },
    };

    response.status(status).json(payload);
  }
}
