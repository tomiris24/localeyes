import mongoose from 'mongoose';

const { Schema } = mongoose;

/// What somebody thinks of the app itself.
///
/// Not a review: a review is about one tour and the traveller who booked it.
/// This is about LocalEyes, written from inside the app, and it is the half
/// of the evidence the panel asks for that no booking can produce.
///
/// The name, address and role are copied in rather than joined later, so a
/// deleted account leaves its feedback readable without leaking anything the
/// account did not already show.
const feedbackSchema = new Schema(
  {
    userId: { type: String, required: true, index: true },
    userName: String,
    userEmail: String,
    role: String,

    /// One to five, or missing: somebody with something to say should not
    /// have to score the app before they can say it.
    rating: { type: Number, min: 1, max: 5 },

    text: { type: String, required: true },
  },
  { timestamps: true, versionKey: false },
);

export const Feedback = mongoose.model('Feedback', feedbackSchema);
