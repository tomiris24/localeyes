import { Router } from 'express';

import { requireUser } from '../auth.js';
import { Booking } from '../models/booking.js';
import { Tour } from '../models/tour.js';

export const toursRouter = Router();

// GET /api/tours?category=Food&q=bazaar&ownerId=<id>
// The feed filters server-side so a phone only downloads what it shows.
toursRouter.get('/', async (req, res) => {
  const { category, q, ownerId } = req.query;
  const filter = {};
  if (category && category !== 'All') filter.category = category;
  if (ownerId) filter.ownerId = ownerId;
  if (q) {
    const term = new RegExp(escapeRegExp(String(q)), 'i');
    filter.$or = [{ title: term }, { area: term }, { summary: term }];
  }
  const tours = await Tour.find(filter).sort({ id: 1 }).lean();
  res.json(tours.map(shape));
});

// A guide publishes a tour. The guide block is built here, from the account,
// so a tour can never claim to be run by somebody else.
toursRouter.post('/', requireUser, async (req, res) => {
  if (req.user.role !== 'guide') {
    return res.status(403).json({ error: 'Only a guide can publish a tour' });
  }

  const problem = validate(req.body ?? {});
  if (problem) return res.status(400).json({ error: problem });

  const owned = await Tour.countDocuments({ ownerId: req.user.id });
  const tour = await Tour.create({
    ...editableFields(req.body),
    id: `t-${Date.now()}`,
    ownerId: req.user.id,
    rating: 0,
    reviewCount: 0,
    reviews: [],
    guide: guideFrom(req.user, owned + 1),
  });

  // "3 tours" on a card has to mean three tours that exist, so every tour
  // this guide has published is brought to the same count.
  await syncTourCount(req.user.id);

  res.status(201).json(shape(tour.toObject()));
});

// A review is earned, not offered: it takes a booking of this tour that the
// guide confirmed and that has not been reviewed yet. That is what makes the
// ratings in this app mean something.
toursRouter.post('/:id/reviews', requireUser, async (req, res) => {
  const tour = await Tour.findOne({ id: req.params.id });
  if (!tour) return res.status(404).json({ error: 'Tour not found' });
  // Belt and braces: booking your own tour is refused as well, so this can
  // only be reached by a booking made before that rule existed.
  if (tour.ownerId && tour.ownerId === req.user.id) {
    return res.status(403).json({ error: 'You cannot review your own tour' });
  }

  const booking = await Booking.findOne({
    tourId: tour.id,
    travellerId: req.user.id,
    status: 'confirmed',
    reviewedAt: null,
  });
  if (!booking) {
    return res.status(403).json({
      error: 'Only a traveller with a confirmed booking can review this tour',
      code: 'no_booking',
    });
  }

  const rating = Number(req.body?.rating);
  const text = String(req.body?.text ?? '').trim();
  if (!(rating >= 1 && rating <= 5)) {
    return res.status(400).json({ error: 'Give it between 1 and 5 stars' });
  }
  if (text.length < 10) {
    return res.status(400).json({ error: 'Write a line about how it went' });
  }

  tour.reviews.push({
    authorId: req.user.id,
    author: req.user.name,
    country: String(req.body?.country ?? '').trim(),
    rating,
    text,
  });

  // The headline rating is the average of what people actually left.
  const sum = tour.reviews.reduce((total, review) => total + review.rating, 0);
  tour.rating = Math.round((sum / tour.reviews.length) * 10) / 10;
  tour.reviewCount = tour.reviews.length;
  await tour.save();

  booking.reviewedAt = new Date();
  await booking.save();

  return res.status(201).json(shape(tour.toObject()));
});

toursRouter.get('/:id', async (req, res) => {
  const tour = await Tour.findOne({ id: req.params.id }).lean();
  if (!tour) return res.status(404).json({ error: 'Tour not found' });
  res.json(shape(tour));
});

toursRouter.put('/:id', requireUser, async (req, res) => {
  const tour = await ownedTour(req, res);
  if (!tour) return undefined;

  const problem = validate(req.body ?? {});
  if (problem) return res.status(400).json({ error: problem });

  tour.set(editableFields(req.body));
  // The name on the tour follows the account, not the form.
  tour.guide = guideFrom(req.user, tour.guide?.tourCount ?? 1);
  await tour.save();

  return res.json(shape(tour.toObject()));
});

toursRouter.delete('/:id', requireUser, async (req, res) => {
  const tour = await ownedTour(req, res);
  if (!tour) return undefined;

  await Tour.deleteOne({ id: tour.id });
  await syncTourCount(req.user.id);
  return res.status(204).end();
});

/// Finds the tour and answers 404 / 403 itself when it is not the caller's.
async function ownedTour(req, res) {
  const tour = await Tour.findOne({ id: req.params.id });
  if (!tour) {
    res.status(404).json({ error: 'Tour not found' });
    return null;
  }
  if (!tour.ownerId || tour.ownerId !== req.user.id) {
    res.status(403).json({ error: 'This tour belongs to another guide' });
    return null;
  }
  return tour;
}

/// Everything a guide may set. `id`, `ownerId`, the guide block and the
/// ratings are the server's business, so they are not read from the body.
function editableFields(body = {}) {
  return {
    title: body.title,
    area: body.area,
    image: body.image,
    imageCredit: body.imageCredit,
    category: body.category,
    pricePerPerson: Number(body.pricePerPerson) || 0,
    duration: body.duration,
    tags: asStringList(body.tags),
    summary: body.summary,
    included: asStringList(body.included),
    route: Array.isArray(body.route) ? body.route : [],
    facts: body.facts ?? {},
    availableDates: asStringList(body.availableDates),
    maxGuests: Number(body.maxGuests) || 8,
  };
}

/// How many tours this guide actually has published, written into every one
/// of them. Called after a tour appears or disappears.
async function syncTourCount(ownerId) {
  const count = await Tour.countDocuments({ ownerId });
  await Tour.updateMany({ ownerId }, { $set: { 'guide.tourCount': count } });
}

/// What a tour looks like on the way out: the stored review keeps its date,
/// the client gets the age that date works out to today.
function shape(tour) {
  if (!tour?.reviews?.length) return tour;
  return {
    ...tour,
    reviews: tour.reviews.map((review) => ({
      ...review,
      timeAgo: review.createdAt ? ageOf(review.createdAt) : review.timeAgo,
    })),
  };
}

function ageOf(date) {
  const days = Math.floor((Date.now() - new Date(date).getTime()) / 86400000);
  if (days < 1) return 'today';
  if (days === 1) return 'yesterday';
  if (days < 7) return `${days} days ago`;
  if (days < 31) {
    const weeks = Math.floor(days / 7);
    return weeks === 1 ? 'a week ago' : `${weeks} weeks ago`;
  }
  const months = Math.floor(days / 30);
  if (months < 12) return months === 1 ? 'a month ago' : `${months} months ago`;
  const years = Math.floor(days / 365);
  return years === 1 ? 'a year ago' : `${years} years ago`;
}

function guideFrom(user, tourCount) {
  return {
    id: user.id,
    name: user.name,
    yearsOfExperience: user.yearsOfExperience ?? 0,
    languages: user.languages ?? [],
    rating: 0,
    tourCount,
    responseTime: user.responseTime || 'new on LocalEyes',
    bio: user.bio || '',
    isVerified: false,
  };
}

function validate(body) {
  if (!body.title || String(body.title).trim().length < 4) {
    return 'Give the tour a title of at least 4 characters';
  }
  if (!body.category) return 'Pick a category';
  if (!(Number(body.pricePerPerson) > 0)) {
    return 'Set a price per person';
  }
  if (!body.summary || String(body.summary).trim().length < 20) {
    return 'Describe the tour in at least 20 characters';
  }
  if (asStringList(body.availableDates).length === 0) {
    return 'Add at least one date you can run it';
  }
  return null;
}

function asStringList(value) {
  return Array.isArray(value)
    ? value.map(String).map((s) => s.trim()).filter(Boolean)
    : [];
}

function escapeRegExp(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}
