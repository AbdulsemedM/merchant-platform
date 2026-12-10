import { HttpStatus, Injectable, NotFoundException } from '@nestjs/common';
import { eq } from 'drizzle-orm';
import { AppError } from '../common/app-error.js';
import { isUniqueViolation } from '../database/errors.js';
import { users } from '../database/schema.js';
import { TenantDb } from '../database/tenant-db.js';
import type { UpdateMeBody } from './auth.schemas.js';
import { toPublicUser } from './auth.service.js';
import { normalizePhone } from './identifier.js';

@Injectable()
export class UsersService {
  constructor(private readonly db: TenantDb) {}

  async get(userId: string) {
    const [user] = await this.db.anonymous((tx) => tx.select().from(users).where(eq(users.id, userId)));
    if (!user) throw new NotFoundException();
    return toPublicUser(user);
  }

  async update(userId: string, body: UpdateMeBody) {
    let phone: string | null | undefined = undefined;
    if (body.phone !== undefined) {
      // Required (slice 1b §4.7): it can be changed, not removed.
      if (body.phone === null || body.phone === '') {
        throw new AppError(HttpStatus.BAD_REQUEST, 'phone_required', 'A phone number is required.');
      }
      phone = normalizePhone(body.phone);
      if (phone === null && body.phone) {
        throw new AppError(HttpStatus.BAD_REQUEST, 'invalid_phone', 'Enter an Ethiopian mobile number (09… or 07…).');
      }
    }
    try {
      const [user] = await this.db.anonymous((tx) =>
        tx.update(users).set({ name: body.name, phone, language: body.language }).where(eq(users.id, userId)).returning(),
      );
      if (!user) throw new NotFoundException();
      return toPublicUser(user);
    } catch (error) {
      if (isUniqueViolation(error)) {
        throw new AppError(
          HttpStatus.CONFLICT,
          'phone_taken',
          'This number is linked to another account. Sign in with email or contact support.',
        );
      }
      throw error;
    }
  }
}
