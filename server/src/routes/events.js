import { Router } from 'express';

import { optionalUser } from '../auth.js';
import { AppEvent } from '../models/event.js';

export const eventsRouter = Router();

const ALLOWED = [
  'app_opened',
  'signed_up',
  'signed_in',
  'tour_viewed',
  'tour_saved',
  'match_used',
  'cart_add',
  'booking_requested',
  'meetup_requested',
  'tour_published',
  'local_published',
];

// The app reports what happened. Unknown names are dropped rather than
// stored, so the funnel cannot be polluted by an old build or a stray caller.
eventsRouter.post('/', optionalUser, async (req, res) => {
  const { name, props } = req.body ?? {};
  if (!ALLOWED.includes(name)) {
    return res.status(400).json({ error: 'Unknown event' });
  }

  await AppEvent.create({
    name,
    accountId: req.user?.id ?? null,
    props: asLabels(props),
  });
  return res.status(201).json({ ok: true });
});

// The funnel, as the defense panel asks to see it: how many of each event and
// how many different people did it.
eventsRouter.get('/summary', async (_req, res) => {
  const summary = await AppEvent.aggregate([
    {
      $group: {
        _id: '$name',
        count: { $sum: 1 },
        accounts: { $addToSet: '$accountId' },
        last: { $max: '$createdAt' },
      },
    },
    {
      $project: {
        _id: 0,
        name: '$_id',
        count: 1,
        // Anonymous events have no account; they count once, not as a person.
        people: { $size: { $setDifference: ['$accounts', [null]] } },
        last: 1,
      },
    },
    { $sort: { count: -1 } },
  ]);
  res.json(summary);
});

/// Short labels only: a category, a screen name. Anything long is cut.
function asLabels(props) {
  if (!props || typeof props !== 'object') return {};
  return Object.fromEntries(
    Object.entries(props)
      .slice(0, 5)
      .map(([key, value]) => [key, String(value).slice(0, 40)]),
  );
}
