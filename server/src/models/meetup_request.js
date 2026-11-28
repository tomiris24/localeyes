import mongoose from 'mongoose';

const { Schema } = mongoose;

// What the meetup form sends: who it is for, when, where and what was said.
const meetupRequestSchema = new Schema(
  {
    localId: { type: String, required: true, index: true },

    // Set when the request came from a signed-in account, so the traveller
    // can see what they sent and the local knows who is asking.
    travellerId: { type: String, index: true, default: null },

    travellerName: { type: String, required: true },
    when: String,
    meetingPlace: String,
    message: String,
    status: {
      type: String,
      enum: ['pending', 'accepted', 'declined'],
      default: 'pending',
    },
  },
  { timestamps: true, versionKey: false },
);

export const MeetupRequest = mongoose.model(
  'MeetupRequest',
  meetupRequestSchema,
);
