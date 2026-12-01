import mongoose from 'mongoose';

const { Schema } = mongoose;

export const BOOKING_STATUS = [
  'pending',
  'confirmed',
  'declined',
  'cancelled',
];

/// A request to join a tour on a date, from a traveller to the guide who runs
/// it. The title and the price are copied in: what was agreed should not
/// change because the tour was edited afterwards.
const bookingSchema = new Schema(
  {
    tourId: { type: String, required: true, index: true },
    tourTitle: String,

    // The guide's account, so a guide can list what came in.
    ownerId: { type: String, index: true, default: null },

    travellerId: { type: String, required: true, index: true },
    travellerName: String,

    date: String,
    guests: { type: Number, default: 1 },
    pricePerPerson: { type: Number, default: 0 },
    total: { type: Number, default: 0 },

    status: { type: String, enum: BOOKING_STATUS, default: 'pending' },

    // Set once the traveller has left their review, so a tour cannot be
    // rated twice off one booking.
    reviewedAt: { type: Date, default: null },
  },
  { timestamps: true, versionKey: false },
);

export const Booking = mongoose.model('Booking', bookingSchema);
