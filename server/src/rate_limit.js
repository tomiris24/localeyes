/// A small fixed-window limiter, kept in memory.
///
/// It exists for the sign-in routes: without it a public deployment hands
/// anybody an unlimited password-guessing loop. One process holds the counts,
/// which is enough while the API runs as a single instance — behind several
/// instances each one would count on its own.
export function rateLimit({ windowMs, max, message }) {
  const hits = new Map();

  return function limiter(req, res, next) {
    const now = Date.now();
    const key = req.ip ?? 'unknown';
    const entry = hits.get(key);

    if (!entry || now > entry.resetAt) {
      hits.set(key, { count: 1, resetAt: now + windowMs });
      if (hits.size > 10000) sweep(hits, now);
      return next();
    }

    entry.count += 1;
    if (entry.count > max) {
      res.set('Retry-After', String(Math.ceil((entry.resetAt - now) / 1000)));
      return res.status(429).json({ error: message });
    }
    next();
  };
}

function sweep(hits, now) {
  for (const [key, entry] of hits) {
    if (now > entry.resetAt) hits.delete(key);
  }
}
