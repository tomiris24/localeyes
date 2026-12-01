import mongoose from 'mongoose';

const { Schema } = mongoose;

/// One thing that happened in the app, for the funnel.
///
/// Deliberately thin: a name, which account it came from, and a few short
/// labels. No message text, no email, nothing that identifies a person on its
/// own — the account id is enough to count people and can be deleted with the
/// account.
const eventSchema = new Schema(
  {
    name: { type: String, required: true, index: true },
    accountId: { type: String, index: true, default: null },
    props: { type: Map, of: String, default: {} },
  },
  { timestamps: { createdAt: true, updatedAt: false }, versionKey: false },
);

export const AppEvent = mongoose.model('AppEvent', eventSchema);
