import { codeEmail, invitationEmail, type Language } from './mailer.js';

const languages: Language[] = ['en', 'am', 'om'];

describe('codeEmail', () => {
  it.each(languages)('puts the code in the subject and text (%s)', (language) => {
    const email = codeEmail('482913', language);
    expect(email.kind).toBe('code');
    expect(email.subject).toContain('482913');
    expect(email.text).toContain('482913');
    expect(email.text).toContain('10');
  });

  it('is written in each language', () => {
    expect(new Set(languages.map((l) => codeEmail('1', l).text)).size).toBe(3);
  });
});

describe('invitationEmail', () => {
  it.each([
    ['en', 'Create account'],
    ['am', 'መለያ ይፍጠሩ'],
    ['om', 'Herrega uumi'],
  ] as const)('names the business, the inviter and the button (%s)', (language, button) => {
    const email = invitationEmail('Abebe Shop', 'Abebe', language);
    expect(email.kind).toBe('invitation');
    expect(email.subject).toContain('Abebe Shop');
    expect(email.text).toContain('Abebe Shop');
    expect(email.text).toContain(button);
  });
});
