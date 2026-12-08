import { HttpException } from '@nestjs/common';

/**
 * An error with a stable machine-readable `code` for clients (slice 1 spec §7:
 * every error body is `{ code, message, details? }`). `headers` are added to
 * the response, e.g. `Retry-After`.
 */
export class AppError extends HttpException {
  constructor(
    status: number,
    readonly code: string,
    message: string,
    readonly details?: Record<string, unknown>,
    readonly headers?: Record<string, string>,
  ) {
    super({ code, message, details }, status);
  }
}
