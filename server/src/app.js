import cors from 'cors';
import express from 'express';
import mongoose from 'mongoose';

import { adminRouter } from './routes/admin.js';
import { authRouter } from './routes/auth.js';
import { bookingsRouter } from './routes/bookings.js';
import { catalogRouter } from './routes/catalog.js';
import { chatsRouter } from './routes/chats.js';
import { eventsRouter } from './routes/events.js';
import { feedbackRouter } from './routes/feedback.js';
import { localsRouter } from './routes/locals.js';
import { meetupsRouter } from './routes/meetups.js';
import { meRouter } from './routes/me.js';
import { plansRouter } from './routes/plans.js';
import { spotsRouter } from './routes/spots.js';
import { taxonomyRouter } from './routes/taxonomy.js';
import { toursRouter } from './routes/tours.js';
import { rateLimit } from './rate_limit.js';
import { uploadsDir, uploadsRouter } from './routes/uploads.js';

/// Which sites the browser may call this API from. Empty means "anywhere",
/// which is what local development wants; a deployment sets the list so a
/// page on somebody else's domain cannot spend this API's quota.
function allowedOrigins() {
  return (process.env.ALLOWED_ORIGINS ?? '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean);
}

export function createApp() {
  const app = express();

  // Render and the like put a proxy in front, so the client address is in
  // X-Forwarded-For. Without this the rate limiter counts every visitor as
  // the same one.
  app.set('trust proxy', 1);

  const origins = allowedOrigins();
  app.use(cors({ origin: origins.length === 0 ? true : origins }));
  // Photographs arrive as base64 in a JSON body, so the default 100 kB limit
  // is far too small; 8 MB leaves room for a 3 MB picture once encoded.
  app.use(express.json({ limit: '8mb' }));
  // The admin page approves a claim with a plain form post.
  app.use(express.urlencoded({ extended: false }));

  // The uploaded pictures, served straight off disk.
  app.use('/uploads', express.static(uploadsDir.pathname));

  app.get('/api/health', (_req, res) => {
    res.json({
      status: 'ok',
      db: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected',
    });
  });

  // Sign-in and sign-up are the two routes worth guessing at, so they are the
  // two that are capped.
  app.use(
    '/api/auth',
    rateLimit({
      windowMs: 15 * 60 * 1000,
      max: 20,
      message: 'Too many attempts. Wait a few minutes and try again.',
    }),
    authRouter,
  );
  app.use('/api/me', meRouter);
  app.use('/api/admin', adminRouter);
  app.use('/api/plans', plansRouter);
  app.use('/api/bookings', bookingsRouter);
  app.use('/api/meetups', meetupsRouter);
  app.use('/api/events', eventsRouter);
  app.use('/api/feedback', feedbackRouter);
  app.use('/api/chats', chatsRouter);
  app.use('/api/uploads', uploadsRouter);
  app.use('/api/tours', toursRouter);
  app.use('/api/locals', localsRouter);
  app.use('/api/spots', spotsRouter);
  app.use('/api/catalog', catalogRouter);
  app.use('/api/taxonomy', taxonomyRouter);

  app.use((_req, res) => res.status(404).json({ error: 'Not found' }));

  // One place where a thrown error becomes a JSON body, so no route needs a
  // try/catch of its own.
  app.use((error, _req, res, _next) => {
    console.error(error);
    res.status(500).json({ error: 'Internal server error' });
  });

  return app;
}
