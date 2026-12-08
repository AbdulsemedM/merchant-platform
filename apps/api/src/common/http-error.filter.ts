import { type ArgumentsHost, Catch, type ExceptionFilter, HttpException, HttpStatus, Logger } from '@nestjs/common';
import type { Response } from 'express';
import { AppError } from './app-error.js';

const CODE_BY_STATUS: Record<number, string> = {
  400: 'bad_request',
  401: 'unauthorized',
  403: 'forbidden',
  404: 'not_found',
  409: 'conflict',
  413: 'payload_too_large',
  422: 'unprocessable',
  429: 'too_many_requests',
  503: 'service_unavailable',
};

/** Every error leaves as `{ code, message, details? }`. Headers set by throwers (e.g. `WWW-Authenticate`) are kept. */
@Catch()
export class HttpErrorFilter implements ExceptionFilter {
  private readonly logger = new Logger(HttpErrorFilter.name);

  catch(exception: unknown, host: ArgumentsHost) {
    const res = host.switchToHttp().getResponse<Response>();

    if (exception instanceof AppError) {
      for (const [name, value] of Object.entries(exception.headers ?? {})) res.setHeader(name, value);
      res.status(exception.getStatus()).json({ code: exception.code, message: exception.message, details: exception.details });
      return;
    }

    if (exception instanceof HttpException) {
      const status = exception.getStatus();
      const body = exception.getResponse() as string | { message?: string | string[]; errorCode?: string };
      if (typeof body === 'string') {
        res.status(status).json({ code: CODE_BY_STATUS[status] ?? 'error', message: body });
        return;
      }
      const { message, errorCode, statusCode: _statusCode, ...rest } = body as Record<string, unknown> & {
        message?: string | string[];
        errorCode?: string;
      };
      // Nest's default body has `error: 'Not Found'` etc.; Terminus uses `error` for the failing dependencies.
      if (typeof rest.error === 'string') delete rest.error;
      const code = errorCode || CODE_BY_STATUS[status] || 'error';
      // Anything else the thrower reported (e.g. Terminus's per-dependency status) goes under details.
      const details = Object.keys(rest).length > 0 ? rest : undefined;
      res.status(status).json({ code, message: [message ?? exception.message].flat().join('; '), details });
      return;
    }

    this.logger.error(exception);
    res.status(HttpStatus.INTERNAL_SERVER_ERROR).json({ code: 'internal_error', message: 'Internal server error' });
  }
}
