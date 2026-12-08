import { Router } from 'express';

import { requireUser } from '../auth.js';
import { Feedback } from '../models/feedback.js';

export const feedbackRouter = Router();

const MAX_LENGTH = 1000;

/// "Here is what I think of the app." Signed in, because an anonymous box
/// collects noise and the admin page has to be able to say who said it.
feedbackRouter.post('/', requireUser, async (req, res) => {
  const text = String(req.body?.text ?? '').trim().slice(0, MAX_LENGTH);
  if (text.length < 2) {
    return res.status(400).json({ error: 'Write a sentence first' });
  }

  const raw = req.body?.rating;
  const rating = raw === null || raw === undefined || raw === '' ? undefined : Number(raw);
  if (rating !== undefined && (!Number.isInteger(rating) || rating < 1 || rating > 5)) {
    return res.status(400).json({ error: 'A rating is one to five stars' });
  }

  const entry = await Feedback.create({
    userId: req.user.id,
    userName: req.user.name,
    userEmail: req.user.email,
    role: req.user.role,
    rating,
    text,
  });

  return res.status(201).json(toPublic(entry.toObject()));
});

/// What this account has already sent, newest first — so the app can show it
/// back instead of pretending nothing was said.
feedbackRouter.get('/mine', requireUser, async (req, res) => {
  const entries = await Feedback.find({ userId: req.user.id })
    .sort({ createdAt: -1 })
    .lean();
  res.json(entries.map(toPublic));
});

function toPublic(entry) {
  return {
    id: entry._id.toString(),
    rating: entry.rating ?? null,
    text: entry.text,
    createdAt: entry.createdAt,
  };
}
