import mongoose from 'mongoose';

const { Schema } = mongoose;

/// A one-time code that lets somebody who lost their password set a new one.
///
/// The code itself is never stored — only its hash, the same way a password
/// is — so a copy of this collection does not open a single account. It is
/// good for half an hour, works once, and a new request invalidates the ones
/// before it.
const passwordResetSchema = new Schema(
  {
    userId: { type: String, required: true, index: true },
    email: { type: String, required: true, index: true },
    codeHash: { type: String, required: true },
    expiresAt: { type: Date, required: true },
    usedAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);

export const PasswordReset = mongoose.model(
  'PasswordReset',
  passwordResetSchema,
);
