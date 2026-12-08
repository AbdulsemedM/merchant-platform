import { Injectable } from '@nestjs/common';
import { AuthenticationRegistry, type JwtClaims, JwtBearerProvider } from '@nestjs/authentication';
import { eq } from 'drizzle-orm';
import { users } from '../database/schema.js';
import { TenantDb } from '../database/tenant-db.js';
import type { Language } from './mailer.js';

/** The signed-in caller, loaded fresh on every request. */
export interface AuthUser {
  id: string;
  email: string;
  name: string | null;
  phone: string | null;
  language: Language;
  /** The registered device the access token was issued to. */
  deviceId: string;
}

declare module '@nestjs/authentication' {
  interface AuthenticationTypes {
    user: AuthUser;
    refreshTokens: false;
  }
}

@Injectable()
export class JwtAuth extends JwtBearerProvider<AuthUser> {
  constructor(
    private readonly db: TenantDb,
    registry: AuthenticationRegistry,
  ) {
    super();
    registry.registerProvider(this);
  }

  async validate(claims: JwtClaims): Promise<AuthUser | null> {
    const deviceId = typeof claims.did === 'string' ? claims.did : null;
    if (!claims.sub || !deviceId) return null;
    const [user] = await this.db.anonymous((tx) => tx.select().from(users).where(eq(users.id, claims.sub!)));
    if (!user) return null;
    return { id: user.id, email: user.email, name: user.name, phone: user.phone, language: user.language, deviceId };
  }
}
