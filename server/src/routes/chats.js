import { Router } from 'express';

import { requireUser } from '../auth.js';
import { Message, threadIdFor } from '../models/message.js';
import { User } from '../models/user.js';

export const chatsRouter = Router();

// Every conversation this account is in, newest first, with the last line of
// each — what a chat list needs and nothing more.
chatsRouter.get('/', requireUser, async (req, res) => {
  const id = req.user.id;
  const messages = await Message.find({
    $or: [{ fromId: id }, { toId: id }],
  })
    .sort({ createdAt: -1 })
    .lean();

  const threads = new Map();
  for (const message of messages) {
    if (threads.has(message.threadId)) continue;
    const peerId = message.fromId === id ? message.toId : message.fromId;
    threads.set(message.threadId, {
      threadId: message.threadId,
      peerId,
      lastText: message.text,
      lastAt: message.createdAt,
      unread: 0,
    });
  }

  // How many of the other side's lines are still unread.
  for (const message of messages) {
    const thread = threads.get(message.threadId);
    if (thread && message.toId === id && !message.readAt) thread.unread += 1;
  }

  const peers = await User.find({
    _id: { $in: [...threads.values()].map((t) => t.peerId) },
  }).lean();
  const names = new Map(peers.map((p) => [p._id.toString(), p.name]));

  res.json(
    [...threads.values()].map((thread) => ({
      ...thread,
      peerName: names.get(thread.peerId) ?? 'Somebody',
    })),
  );
});

chatsRouter.get('/:peerId', requireUser, async (req, res) => {
  const threadId = threadIdFor(req.user.id, req.params.peerId);
  const messages = await Message.find({ threadId })
    .sort({ createdAt: 1 })
    .lean();

  // Opening the thread is reading it.
  await Message.updateMany(
    { threadId, toId: req.user.id, readAt: null },
    { $set: { readAt: new Date() } },
  );

  res.json(messages);
});

chatsRouter.post('/:peerId', requireUser, async (req, res) => {
  const text = String(req.body?.text ?? '').trim();
  if (text.length === 0) return res.status(400).json({ error: 'Write something first' });
  if (text.length > 2000) {
    return res.status(400).json({ error: 'That message is too long' });
  }

  const peer = await User.findById(req.params.peerId).catch(() => null);
  if (!peer) return res.status(404).json({ error: 'That account is gone' });
  if (peer.id === req.user.id) {
    return res.status(400).json({ error: 'You cannot message yourself' });
  }

  const message = await Message.create({
    threadId: threadIdFor(req.user.id, peer.id),
    fromId: req.user.id,
    fromName: req.user.name,
    toId: peer.id,
    text,
  });

  return res.status(201).json(message.toObject());
});
