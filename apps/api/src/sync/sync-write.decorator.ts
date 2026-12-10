import { applyDecorators } from '@nestjs/common';
import { ApiHeader, ApiResponse } from '@nestjs/swagger';
import { errorBody } from '../auth/auth.schemas.js';
import { AcceptsActor } from '../business/business-access.js';

/**
 * A write that phones send through sync (slice 2 spec §7): idempotent on
 * `Idempotency-Key`, versioned with `If-Match`, and accepting `X-Actor-Id`.
 */
export const SyncWrite = () =>
  applyDecorators(
    AcceptsActor(),
    ApiHeader({ name: 'Idempotency-Key', required: false, description: 'Applied once; a repeat gets the stored answer (Idempotent-Replayed: true).' }),
    ApiHeader({ name: 'If-Match', required: false, description: 'The version the change was made against; a stale one is 412.' }),
    ApiHeader({ name: 'X-Actor-Id', required: false, description: 'Who made the change, when a shared phone sends someone else\'s queued work.' }),
    ApiResponse({ status: 422, standardSchema: errorBody, description: 'idempotency_key_reused' }),
    ApiResponse({ status: 400, standardSchema: errorBody, description: 'invalid_idempotency_key or invalid_if_match' }),
  );
