import { Router } from 'express';

import { requireUser } from '../auth.js';
import { PlanRequest } from '../models/plan_request.js';
import { PLANS } from '../models/user.js';

export const plansRouter = Router();

/// The pricing from the business model, in one place on the server so a
/// change does not need a new build of the app.
///
/// The value metric is a confirmed booking: the tiers buy the take rate
/// down, and nothing is charged for listing.
export const PLAN_OFFERS = [
  {
    id: 'free',
    name: 'Listed',
    price: 0,
    currency: 'USD',
    takeRate: 15,
    summary: 'For a guide trying the platform. No fixed cost, no risk.',
    features: [
      'Publish and manage your own tours',
      'Bookings, reviews and chat',
      '15% of each confirmed booking',
    ],
  },
  {
    id: 'pro',
    name: 'Pro',
    price: 19,
    currency: 'USD',
    takeRate: 10,
    summary: 'Pays for itself at six bookings a month.',
    features: [
      'Everything in Listed',
      'Priority in the feed',
      'Identity verification',
      'Calendar analytics',
      '10% of each confirmed booking',
    ],
  },
  {
    id: 'studio',
    name: 'Studio',
    price: 49,
    currency: 'USD',
    takeRate: 7,
    summary: 'For a small team of guides with corporate groups.',
    features: [
      'Everything in Pro',
      'Several guide profiles',
      'Featured placement',
      'Exports and invoicing',
      '7% of each confirmed booking',
    ],
  },
];

/// The tiers and how to pay for one. Public: a guide deciding whether to
/// sign up should be able to see the price first.
plansRouter.get('/', (_req, res) => {
  res.json({
    plans: PLAN_OFFERS,
    // Payments do not run through the app yet — taking card payments needs a
    // registered business and an acquiring contract — so this is where the
    // transfer goes. Empty until the deployment sets it.
    paymentInstructions: process.env.PAYMENT_INSTRUCTIONS ?? '',
  });
});

/// "I have paid for this tier." Nothing is granted here: it opens a request
/// that somebody has to match against an actual transfer.
plansRouter.post('/request', requireUser, async (req, res) => {
  const { plan, note } = req.body ?? {};

  if (!PLANS.includes(plan) || plan === 'free') {
    return res.status(400).json({ error: 'Choose a paid plan' });
  }
  if (req.user.role !== 'guide') {
    return res.status(403).json({ error: 'Only a guide pays for a tier' });
  }
  if (req.user.plan === plan) {
    return res.status(409).json({ error: `You are already on ${plan}` });
  }

  const open = await PlanRequest.findOne({
    userId: req.user.id,
    status: 'pending',
  });
  if (open) {
    return res.status(409).json({
      error: 'You already have a request waiting. We will come back to you.',
      code: 'request_open',
    });
  }

  const request = await PlanRequest.create({
    userId: req.user.id,
    userName: req.user.name,
    userEmail: req.user.email,
    plan,
    note: String(note ?? '').trim().slice(0, 500),
  });

  return res.status(201).json(request.toObject());
});

/// What this account has asked for, so the app can say "waiting" instead of
/// offering the same button again.
plansRouter.get('/request', requireUser, async (req, res) => {
  const request = await PlanRequest.findOne({ userId: req.user.id })
    .sort({ createdAt: -1 })
    .lean();
  // An empty object rather than null: the client reads a JSON object here,
  // and "nothing asked for yet" is not an error.
  res.json(request ?? {});
});
