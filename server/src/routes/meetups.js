import { Router } from 'express';

import { requireUser } from '../auth.js';
import { MeetupRequest } from '../models/meetup_request.js';

export const meetupsRouter = Router();

// The local answers a "let's meet" request. Only the account whose local
// profile it was sent to may.
meetupsRouter.patch('/:id', requireUser, async (req, res) => {
  const { status } = req.body ?? {};
  if (!['pending', 'accepted', 'declined'].includes(status)) {
    return res.status(400).json({ error: 'Unknown status' });
  }

  const request = await MeetupRequest.findById(req.params.id);
  if (!request) return res.status(404).json({ error: 'Request not found' });
  if (!req.user.localId || req.user.localId !== request.localId) {
    return res.status(403).json({ error: 'This request is for someone else' });
  }

  request.status = status;
  await request.save();
  return res.json(request.toObject());
});
