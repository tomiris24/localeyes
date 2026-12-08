import { randomInt } from 'node:crypto';

import bcrypt from 'bcryptjs';
import { Router } from 'express';

import { requireUser, signToken } from '../auth.js';
import { sendMail } from '../mailer.js';
import { PasswordReset } from '../models/password_reset.js';
import { ROLES, User } from '../models/user.js';

export const authRouter = Router();

const MIN_PASSWORD = 6;

/// How long a reset code is worth anything. Long enough to find the mail,
/// short enough that a code read over somebody's shoulder is useless by the
/// time it is used.
const CODE_MINUTES = 30;

// One account per email. Asking to register with one that is already taken is
// not an error the traveller should have to decode: the app turns this answer
// into "you already have an account, sign in instead".
authRouter.post('/register', async (req, res) => {
  const { name, email, password, role } = req.body ?? {};

  const problem = validate({ name, email, password });
  if (problem) return res.status(400).json({ error: problem });

  const taken = await User.exists({ email: String(email).toLowerCase() });
  if (taken) {
    return res.status(409).json({
      error: 'An account with this email already exists. Sign in instead.',
      code: 'email_taken',
    });
  }

  const user = await User.create({
    acceptedTermsAt: req.body?.acceptedTerms ? new Date() : null,
    name: String(name).trim(),
    email: String(email).toLowerCase().trim(),
    passwordHash: await bcrypt.hash(String(password), 10),
    role: ROLES.includes(role) ? role : 'traveller',
  });

  res.status(201).json({ token: signToken(user), user: user.toPublic() });
});

authRouter.post('/login', async (req, res) => {
  const { email, password } = req.body ?? {};
  if (!email || !password) {
    return res.status(400).json({ error: 'Enter your email and password' });
  }

  const user = await User.findOne({ email: String(email).toLowerCase().trim() });
  // The same answer whether the email is unknown or the password is wrong:
  // otherwise this endpoint tells anyone who asks which emails are registered.
  const ok =
    user && (await bcrypt.compare(String(password), user.passwordHash));
  if (!ok) return res.status(401).json({ error: 'Wrong email or password' });

  res.json({ token: signToken(user), user: user.toPublic() });
});

// The app calls this at launch with the token it kept, to find out whether the
// session is still good.
authRouter.get('/me', requireUser, (req, res) => {
  res.json({ user: req.user.toPublic() });
});

/// "I forgot my password." Sends a six-digit code to the address, if it
/// belongs to an account.
///
/// The answer is the same either way. An endpoint that says "no such account"
/// is a free check of which addresses are registered here, and that is a
/// worse leak than a wasted email.
authRouter.post('/forgot', async (req, res) => {
  const email = String(req.body?.email ?? '').toLowerCase().trim();
  const answer = {
    ok: true,
    message: 'If that address has an account, the code is on its way.',
  };
  if (!email) return res.json(answer);

  const user = await User.findOne({ email });
  if (!user) return res.json(answer);

  // A new request makes the previous codes useless: only the newest one works.
  await PasswordReset.deleteMany({ userId: user.id, usedAt: null });

  const code = String(randomInt(0, 1_000_000)).padStart(6, '0');
  await PasswordReset.create({
    userId: user.id,
    email,
    codeHash: await bcrypt.hash(code, 10),
    expiresAt: new Date(Date.now() + CODE_MINUTES * 60 * 1000),
  });

  // We never mail a password — only a code that buys the right to choose one.
  // Not awaited: an SMTP server that hangs must not hold up the answer, which
  // says nothing about the address anyway. Failures are logged by the mailer.
  sendMail({
    to: email,
    subject: 'Your LocalEyes reset code',
    text:
      `${user.name},\n\n` +
      `Your code is ${code}. It works once and expires in ${CODE_MINUTES} ` +
      'minutes.\n\n' +
      'Type it in the app and choose a new password. If you did not ask for ' +
      'this, ignore this message — nothing has changed on your account.\n\n' +
      'LocalEyes',
  }).catch((error) => console.error(`[mail] reset code: ${error.message}`));

  return res.json(answer);
});

/// The second half: the code, and the password it buys.
authRouter.post('/reset', async (req, res) => {
  const email = String(req.body?.email ?? '').toLowerCase().trim();
  const code = String(req.body?.code ?? '').trim();
  const password = String(req.body?.password ?? '');

  if (password.length < MIN_PASSWORD) {
    return res.status(400).json({
      error: `Password must be at least ${MIN_PASSWORD} characters`,
    });
  }

  const reset = await PasswordReset.findOne({ email, usedAt: null }).sort({
    createdAt: -1,
  });
  // One message for every way this can fail, so the endpoint cannot be used
  // to work out which addresses have a code waiting.
  const refuse = () =>
    res.status(400).json({ error: 'That code is wrong or has expired' });

  if (!reset || reset.expiresAt < new Date()) return refuse();
  if (!(await bcrypt.compare(code, reset.codeHash))) return refuse();

  const user = await User.findById(reset.userId);
  if (!user) return refuse();

  user.passwordHash = await bcrypt.hash(password, 10);
  await user.save();

  reset.usedAt = new Date();
  await reset.save();

  // Signed in straight away: they have just proved both the address and the
  // new password, and a form that sends you back to the login screen is a
  // small cruelty.
  return res.json({ token: signToken(user), user: user.toPublic() });
});

// Only the domain's dot counts: "name.surname@narxoz.kz" is an ordinary
// address, so looking at the first dot in the whole string would turn away
// most university and company mailboxes.
function isEmail(value) {
  const address = String(value ?? '').trim();
  const at = address.indexOf('@');
  if (at < 1) return false;
  const domain = address.slice(at + 1);
  return (
    domain.includes('.') &&
    !domain.includes('@') &&
    !domain.startsWith('.') &&
    !domain.endsWith('.')
  );
}

function validate({ name, email, password }) {
  if (!name || String(name).trim().length < 2) return 'Enter your full name';
  if (!isEmail(email)) return 'Enter a valid email';
  if (!password || String(password).length < MIN_PASSWORD) {
    return `Password must be at least ${MIN_PASSWORD} characters`;
  }
  return null;
}
