import { Router } from 'express';

import { requireUser } from '../auth.js';
import { AppEvent } from '../models/event.js';
import { Booking } from '../models/booking.js';
import { LocalPerson } from '../models/local_person.js';
import { MeetupRequest } from '../models/meetup_request.js';
import { Message } from '../models/message.js';
import { PlanRequest } from '../models/plan_request.js';
import { Tour } from '../models/tour.js';

export const meRouter = Router();

// Everything that belongs to the signed-in account and is not a screen of its
// own: the saved lists, the interests, the local profile.
meRouter.get('/', requireUser, (req, res) => {
  res.json({ user: req.user.toPublic() });
});

// The right to be forgotten, done properly: the account and everything that
// points back at it go, in one request, with nothing left to clean up by
// hand.
meRouter.delete('/', requireUser, async (req, res) => {
  const id = req.user.id;

  await Promise.all([
    Booking.deleteMany({ travellerId: id }),
    MeetupRequest.deleteMany({ travellerId: id }),
    AppEvent.deleteMany({ accountId: id }),
    Tour.deleteMany({ ownerId: id }),
    req.user.localId
      ? Promise.all([
          LocalPerson.deleteOne({ id: req.user.localId }),
          MeetupRequest.deleteMany({ localId: req.user.localId }),
        ])
      : Promise.resolve(),
  ]);
  // Bookings made for tours that are now gone go with them.
  await Booking.deleteMany({ ownerId: id });
  await req.user.deleteOne();

  return res.status(204).end();
});

meRouter.patch('/', requireUser, async (req, res) => {
  const { name, interests, bio, languages, responseTime, yearsOfExperience } =
    req.body ?? {};

  let renamed = false;
  if (name !== undefined) {
    if (String(name).trim().length < 2) {
      return res.status(400).json({ error: 'Enter your full name' });
    }
    renamed = String(name).trim() !== req.user.name;
    req.user.name = String(name).trim();
  }
  if (interests !== undefined) req.user.interests = asStringList(interests);
  if (bio !== undefined) req.user.bio = String(bio);
  if (languages !== undefined) req.user.languages = asStringList(languages);
  if (responseTime !== undefined) req.user.responseTime = String(responseTime);
  if (yearsOfExperience !== undefined) {
    req.user.yearsOfExperience = Number(yearsOfExperience) || 0;
  }

  await req.user.save();

  // One name, everywhere it is shown.
  //
  // Half a dozen collections carry a copy of it, written when the record was
  // made: the guide block on a tour, the local profile, the name on a booking
  // the guide reads, a meetup request, a chat line, a plan claim in the admin
  // panel. A price copied onto a booking is the deal and must not move; a
  // name is not part of the deal, so a rename reaches all of them.
  if (renamed) {
    const name = req.user.name;
    const id = req.user.id;
    await Promise.all([
      Tour.updateMany({ ownerId: id }, { $set: { 'guide.name': name } }),
      Tour.updateMany(
        { 'reviews.authorId': id },
        { $set: { 'reviews.$[review].author': name } },
        { arrayFilters: [{ 'review.authorId': id }] },
      ),
      LocalPerson.updateMany({ ownerId: id }, { $set: { name } }),
      Booking.updateMany({ travellerId: id }, { $set: { travellerName: name } }),
      MeetupRequest.updateMany(
        { travellerId: id },
        { $set: { travellerName: name } },
      ),
      Message.updateMany({ fromId: id }, { $set: { fromName: name } }),
      PlanRequest.updateMany({ userId: id }, { $set: { userName: name } }),
    ]);
  }

  return res.json({ user: req.user.toPublic() });
});

// The bookmark, kept on the account so a new phone finds it again.
meRouter.put('/saved', requireUser, async (req, res) => {
  const { tourIds, localIds } = req.body ?? {};
  if (tourIds !== undefined) req.user.savedTourIds = asStringList(tourIds);
  if (localIds !== undefined) req.user.savedLocalIds = asStringList(localIds);
  await req.user.save();

  res.json({
    tourIds: req.user.savedTourIds,
    localIds: req.user.savedLocalIds,
  });
});

meRouter.get('/bookings', requireUser, async (req, res) => {
  const bookings = await Booking.find({ travellerId: req.user.id })
    .sort({ createdAt: -1 })
    .lean();
  res.json(bookings);
});

// What came in for the tours this guide runs.
meRouter.get('/bookings/incoming', requireUser, async (req, res) => {
  const bookings = await Booking.find({ ownerId: req.user.id })
    .sort({ createdAt: -1 })
    .lean();
  res.json(bookings);
});

meRouter.get('/meetups', requireUser, async (req, res) => {
  const requests = await MeetupRequest.find({ travellerId: req.user.id })
    .sort({ createdAt: -1 })
    .lean();
  res.json(requests);
});

// What came in for this account's "meet a local" profile.
meRouter.get('/meetups/incoming', requireUser, async (req, res) => {
  if (!req.user.localId) return res.json([]);
  const requests = await MeetupRequest.find({ localId: req.user.localId })
    .sort({ createdAt: -1 })
    .lean();
  res.json(requests);
});

// "Become a local": creates the profile the Locals tab lists, or updates it.
meRouter.put('/local', requireUser, async (req, res) => {
  const body = req.body ?? {};
  const problem = validateLocal(body);
  if (problem) return res.status(400).json({ error: problem });

  const fields = {
    // The account's name, never a second one typed into this form: a person
    // has one name in the product and it is the one they registered with.
    name: req.user.name,
    age: Number(body.age) || 0,
    neighbourhood: body.neighbourhood,
    oneLiner: body.oneLiner,
    bio: body.bio ?? '',
    languages: Array.isArray(body.languages) ? body.languages : [],
    interests: asStringList(body.interests),
    hangouts: Array.isArray(body.hangouts) ? body.hangouts : [],
    availability: body.availability,
    usualTimes: body.usualTimes,
    cost: body.cost,
    hourlyRate: Number(body.hourlyRate) || 0,
    memberSince: new Date().getFullYear().toString(),
    isPhoneVerified: false,
    ownerId: req.user.id,
  };

  const id = req.user.localId ?? `l-${Date.now()}`;
  const local = await LocalPerson.findOneAndUpdate(
    { id },
    { $set: { ...fields, id } },
    { new: true, upsert: true },
  );

  if (!req.user.localId) {
    req.user.localId = id;
    await req.user.save();
  }

  return res.status(req.user.localId === id ? 200 : 201).json(local.toObject());
});

function validateLocal(body) {
  if (!body.oneLiner || String(body.oneLiner).trim().length < 10) {
    return 'Write one sentence about yourself';
  }
  if (asStringList(body.interests).length === 0) {
    return 'Pick at least one interest';
  }
  return null;
}

function asStringList(value) {
  return Array.isArray(value)
    ? value.map(String).map((s) => s.trim()).filter(Boolean)
    : [];
}
