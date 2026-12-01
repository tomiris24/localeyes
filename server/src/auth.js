import jwt from 'jsonwebtoken';

import { User } from './models/user.js';

const DEV_SECRET = 'localeyes-dev-secret';
const TOKEN_LIFETIME = '30d';

function secret() {
  const fromEnv = process.env.JWT_SECRET;
  if (fromEnv) return fromEnv;
  // Falling back to a secret that is in the repository would let anybody mint
  // a token for any account, so a deployment has to set its own.
  if (process.env.NODE_ENV === 'production') {
    throw new Error('JWT_SECRET must be set when NODE_ENV=production');
  }
  return DEV_SECRET;
}

export function signToken(user) {
  return jwt.sign({ sub: user._id.toString() }, secret(), {
    expiresIn: TOKEN_LIFETIME,
  });
}

/// Puts the user on the request when a token is there, and lets the request
/// through when it is not — for routes that work either way.
export async function optionalUser(req, _res, next) {
  const header = req.get('authorization') ?? '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (token) {
    try {
      const payload = jwt.verify(token, secret());
      req.user = await User.findById(payload.sub);
    } catch {
      req.user = null;
    }
  }
  next();
}

/// Reads `Authorization: Bearer <token>` and puts the user on the request.
export async function requireUser(req, res, next) {
  const header = req.get('authorization') ?? '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: 'Sign in to continue' });

  let payload;
  try {
    payload = jwt.verify(token, secret());
  } catch {
    return res.status(401).json({ error: 'Your session has expired' });
  }

  const user = await User.findById(payload.sub);
  if (!user) return res.status(401).json({ error: 'This account is gone' });

  req.user = user;
  next();
}
