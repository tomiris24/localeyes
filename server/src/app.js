import cors from 'cors';
import express from 'express';
import mongoose from 'mongoose';

import { authRouter } from './routes/auth.js';
import { bookingsRouter } from './routes/bookings.js';
import { catalogRouter } from './routes/catalog.js';
import { chatsRouter } from './routes/chats.js';
import { eventsRouter } from './routes/events.js';
import { localsRouter } from './routes/locals.js';
import { meetupsRouter } from './routes/meetups.js';
import { meRouter } from './routes/me.js';
import { spotsRouter } from './routes/spots.js';
import { taxonomyRouter } from './routes/taxonomy.js';
import { toursRouter } from './routes/tours.js';
import { uploadsDir, uploadsRouter } from './routes/uploads.js';

export function createApp() {
  const app = express();
  app.use(cors());
  // Photographs arrive as base64 in a JSON body, so the default 100 kB limit
  // is far too small; 8 MB leaves room for a 3 MB picture once encoded.
  app.use(express.json({ limit: '8mb' }));

  // The uploaded pictures, served straight off disk.
  app.use('/uploads', express.static(uploadsDir.pathname));

  app.get('/api/health', (_req, res) => {
    res.json({
      status: 'ok',
      db: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected',
    });
  });

  app.use('/api/auth', authRouter);
  app.use('/api/me', meRouter);
  app.use('/api/bookings', bookingsRouter);
  app.use('/api/meetups', meetupsRouter);
  app.use('/api/events', eventsRouter);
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
