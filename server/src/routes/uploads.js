import { randomUUID } from 'node:crypto';
import { mkdir, writeFile } from 'node:fs/promises';

import { Router } from 'express';

import { requireUser } from '../auth.js';

export const uploadsRouter = Router();

/// Where the files land. Outside the database on purpose: a photograph is not
/// a document, and MongoDB is the wrong place to keep megabytes of JPEG.
export const uploadsDir = new URL('../../uploads/', import.meta.url);

const TYPES = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

const MAX_BYTES = 3 * 1024 * 1024;

// A guide sends the photo of their tour as base64, because that keeps the API
// one content type and the client one code path. Real storage (S3 or
// similar) replaces this before launch; the URL the app stores does not have
// to change when it does.
uploadsRouter.post('/', requireUser, async (req, res) => {
  const { data, contentType } = req.body ?? {};
  const extension = TYPES[contentType];
  if (!extension) {
    return res.status(415).json({ error: 'Send a JPEG, PNG or WebP' });
  }
  if (typeof data !== 'string' || data.length === 0) {
    return res.status(400).json({ error: 'The file is empty' });
  }

  const bytes = Buffer.from(data, 'base64');
  if (bytes.length === 0) {
    return res.status(400).json({ error: 'That file could not be read' });
  }
  if (bytes.length > MAX_BYTES) {
    return res.status(413).json({ error: 'Pictures have to be under 3 MB' });
  }

  const name = `${randomUUID()}.${extension}`;
  await mkdir(uploadsDir, { recursive: true });
  await writeFile(new URL(name, uploadsDir), bytes);

  // A path, not a full URL: the app already knows which server it is talking
  // to, and a stored absolute URL would break the day the host changes.
  return res.status(201).json({ path: `/uploads/${name}` });
});
