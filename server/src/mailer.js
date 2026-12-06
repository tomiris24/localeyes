import nodemailer from 'nodemailer';

/// Sending mail from the Gmail account the deployment is given.
///
/// Mail is never required for the API to work: with no credentials set this
/// writes a line to the log and reports that nothing was sent, which is what
/// local development and the tests want. A send that fails is logged and
/// swallowed for the same reason — a password reset or a booking must not
/// fall over because an SMTP server was slow.
let transport = null;

function configured() {
  return Boolean(process.env.SMTP_USER && process.env.SMTP_PASS);
}

function sender() {
  return process.env.MAIL_FROM || `LocalEyes <${process.env.SMTP_USER}>`;
}

export async function sendMail({ to, subject, text }) {
  if (!configured()) {
    console.log(`[mail] not configured, not sent: "${subject}" to ${to}`);
    return false;
  }

  transport ??= nodemailer.createTransport({
    host: process.env.SMTP_HOST || 'smtp.gmail.com',
    port: Number(process.env.SMTP_PORT) || 465,
    secure: true,
    auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS },
  });

  try {
    await transport.sendMail({ from: sender(), to, subject, text });
    return true;
  } catch (error) {
    console.error(`[mail] failed: ${error.message}`);
    return false;
  }
}
