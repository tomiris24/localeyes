import mongoose from 'mongoose';

const { Schema } = mongoose;

/// One line of a conversation between two accounts.
///
/// The thread is identified by the two account ids sorted and joined, so the
/// same pair always lands in the same thread no matter who wrote first, and
/// no separate "conversation" document has to be kept in step.
const messageSchema = new Schema(
  {
    threadId: { type: String, required: true, index: true },
    fromId: { type: String, required: true, index: true },
    fromName: String,
    toId: { type: String, required: true, index: true },
    text: { type: String, required: true },
    readAt: { type: Date, default: null },
  },
  { timestamps: { createdAt: true, updatedAt: false }, versionKey: false },
);

export const Message = mongoose.model('Message', messageSchema);

export function threadIdFor(a, b) {
  return [String(a), String(b)].sort().join(':');
}
