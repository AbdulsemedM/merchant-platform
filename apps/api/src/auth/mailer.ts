import { Injectable, Logger } from '@nestjs/common';

export type Language = 'am' | 'om' | 'en';

/**
 * Sends sign-in codes. The provider is still open (slice 1 spec §11.1), so the
 * only implementation writes codes to the server log for development.
 */
export abstract class Mailer {
  abstract sendSignInCode(to: string, code: string, language: Language): Promise<void>;
  /** "<business> invited you. Install the app and sign in with this email." (slice 1 spec §3.2) */
  abstract sendInvitation(to: string, businessName: string, invitedBy: string, language: Language): Promise<void>;
}

@Injectable()
export class LogMailer extends Mailer {
  private readonly logger = new Logger('Mailer');

  sendSignInCode(to: string, code: string, language: Language): Promise<void> {
    this.logger.warn(`[development mailer] sign-in code for ${to} (${language}): ${code}`);
    return Promise.resolve();
  }

  sendInvitation(to: string, businessName: string, invitedBy: string, language: Language): Promise<void> {
    this.logger.warn(`[development mailer] invitation for ${to} (${language}) to ${businessName}, from ${invitedBy}`);
    return Promise.resolve();
  }
}
