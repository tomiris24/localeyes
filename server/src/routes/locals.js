import { Router } from 'express';

import { requireUser } from '../auth.js';
import { LocalPerson } from '../models/local_person.js';
import { MeetupRequest } from '../models/meetup_request.js';

export const localsRouter = Router();

// GET /api/locals?availability=today&area=Medeu&interest=Coffee
localsRouter.get('/', async (req, res) => {
  const { availability, area, interest } = req.query;
  const filter = {};
  if (availability) filter.availability = availability;
  if (area && area !== 'All areas') filter.neighbourhood = area;
  if (interest) filter.interests = interest;
  const people = await LocalPerson.find(filter).sort({ id: 1 }).lean();
  res.json(people);
});

localsRouter.get('/:id', async (req, res) => {
  const person = await LocalPerson.findOne({ id: req.params.id }).lean();
  if (!person) return res.status(404).json({ error: 'Local not found' });
  res.json(person);
});

// The meetup form posts here. Signed in, always: a stranger asking to meet
// somebody is the one place in this product where anonymity is not a feature,
// and the local has to be able to answer in the chat afterwards.
localsRouter.post('/:id/meetups', requireUser, async (req, res) => {
  const person = await LocalPerson.findOne({ id: req.params.id }).lean();
  if (!person) return res.status(404).json({ error: 'Local not found' });
  if (req.user.localId === person.id) {
    return res.status(400).json({ error: 'That is your own profile' });
  }

  const { when, meetingPlace, message } = req.body ?? {};

  const request = await MeetupRequest.create({
    localId: person.id,
    travellerId: req.user.id,
    // The name on the request is the account's. Nobody introduces themselves
    // to a stranger under a name the product cannot stand behind.
    travellerName: req.user.name,
    when,
    meetingPlace,
    message,
  });
  res.status(201).json(request.toObject());
});

// Who asked to meet somebody, when and where is theirs to read, not the
// internet's: the local reads their own requests through `/api/me/meetups`.
