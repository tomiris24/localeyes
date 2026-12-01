import mongoose from 'mongoose';

const { Schema } = mongoose;

/// A guide saying "I have paid for this tier".
///
/// The money does not pass through the app — it arrives by transfer — so
/// this is a claim, not a payment. It stays `pending` until somebody has
/// checked the transfer actually landed, which is why approving it is an
/// admin route and not something the guide can do.
const planRequestSchema = new Schema(
  {
    userId: { type: String, required: true, index: true },
    userName: String,
    userEmail: String,

    plan: { type: String, required: true },

    /// What the guide says they paid with — the last digits of the sending
    /// number, a transfer id, the time they sent it. Whatever makes the
    /// payment findable on our side.
    note: { type: String, default: '' },

    status: {
      type: String,
      enum: ['pending', 'approved', 'declined'],
      default: 'pending',
      index: true,
    },

    /// Filled in when the transfer has been matched: the receipt or
    /// transaction id that the account's `planProof` then carries.
    proof: { type: String, default: '' },
  },
  { timestamps: true, versionKey: false },
);

export const PlanRequest = mongoose.model('PlanRequest', planRequestSchema);
