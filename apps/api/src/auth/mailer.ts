import { Injectable, Logger } from '@nestjs/common';
import { createTransport, type Transporter } from 'nodemailer';

export type Language = 'am' | 'om' | 'en';

/**
 * Sends sign-in codes and invitations. Gmail in the pilot (D-037) through
 * [SmtpMailer]; without mail settings, [LogMailer] writes them to the log
 * for development and tests.
 */
export abstract class Mailer {
  abstract sendSignInCode(to: string, code: string, language: Language): Promise<void>;
  /** "<business> invited you to Vexon. Install the app, tap Create account …" (slice 1b §3.2) */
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

export interface SmtpSettings {
  host: string;
  port: number;
  user: string;
  password: string;
  /** `Vexon <vexonmailservice@gmail.com>` */
  from: string;
}

/** Email through an SMTP server: Gmail with an app password in the pilot. Never logs a code. */
export class SmtpMailer extends Mailer {
  private readonly logger = new Logger('Mailer');
  private readonly transport: Transporter;

  constructor(private readonly settings: SmtpSettings) {
    super();
    this.transport = createTransport({
      host: settings.host,
      port: settings.port,
      secure: settings.port === 465,
      auth: { user: settings.user, pass: settings.password },
    });
  }

  async sendSignInCode(to: string, code: string, language: Language): Promise<void> {
    await this.send(to, codeEmail(code, language));
  }

  async sendInvitation(to: string, businessName: string, invitedBy: string, language: Language): Promise<void> {
    await this.send(to, invitationEmail(businessName, invitedBy, language));
  }

  private async send(to: string, email: Email) {
    await this.transport.sendMail({ from: this.settings.from, to, subject: email.subject, text: email.text });
    this.logger.log(`Sent a ${email.kind} email`);
  }
}

export interface Email {
  kind: 'code' | 'invitation';
  subject: string;
  text: string;
}

/** The code email, in the person's language. */
export function codeEmail(code: string, language: Language): Email {
  const texts: Record<Language, { subject: string; text: string }> = {
    en: {
      subject: `Your Vexon code: ${code}`,
      text: `Your Vexon code is ${code}.\n\nIt works for 10 minutes. If you didn't ask for it, you can ignore this email.`,
    },
    am: { subject: `የVexon ኮድዎ፦ ${code}`, text: `የVexon ኮድዎ ${code} ነው።\n\nለ10 ደቂቃ ያገለግላል። ይህን ኮድ ያልጠየቁ ከሆነ ይህን ኢሜይል ይተዉት።` },
    om: {
      subject: `Koodii Vexon kee: ${code}`,
      text: `Koodiin Vexon kee ${code} dha.\n\nDaqiiqaa 10f hojjeta. Yoo ati hin gaafanne, imeelii kana dhiisi.`,
    },
  };
  return { kind: 'code', ...texts[language] };
}

/** The invitation email: install the app and create an account with this email. */
export function invitationEmail(businessName: string, invitedBy: string, language: Language): Email {
  const texts: Record<Language, { subject: string; text: string }> = {
    en: {
      subject: `${businessName} invited you to Vexon`,
      text: `${invitedBy} invited you to ${businessName} on Vexon.\n\nInstall the Vexon app, tap "Create account" and use this email address. If you already have an account, sign in and you'll see the invitation.`,
    },
    am: {
      subject: `${businessName} ወደ Vexon ጋብዞዎታል`,
      text: `${invitedBy} በVexon ላይ ወደ ${businessName} ጋብዞዎታል።\n\nየVexon መተግበሪያን ይጫኑ፣ «መለያ ይፍጠሩ» የሚለውን ይንኩ፣ ይህንንም ኢሜይል ይጠቀሙ። መለያ ካለዎት ይግቡ፤ ግብዣውን ያገኙታል።`,
    },
    om: {
      subject: `${businessName} Vexon irratti si affeere`,
      text: `${invitedBy} Vexon irratti ${businessName}tti si affeere.\n\nAppii Vexon buufadhu, «Herrega uumi» tuqi, imeelii kanas fayyadami. Yoo herrega qabaatte, seeni; affeerraa ni argatta.`,
    },
  };
  return { kind: 'invitation', ...texts[language] };
}
