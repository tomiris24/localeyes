import mongoose from 'mongoose';

const { Schema } = mongoose;

export const ROLES = ['traveller', 'guide'];

// What a guide pays for, from the pricing in the business model: Listed is
// free and keeps the full 15 % take rate, Pro and Studio buy it down.
export const PLANS = ['free', 'pro', 'studio'];

const userSchema = new Schema(
  {
    name: { type: String, required: true, trim: true },
    // Stored lowercase so "Tomiris@..." and "tomiris@..." are one account.
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },
    passwordHash: { type: String, required: true },
    role: { type: String, enum: ROLES, default: 'traveller' },

    // What the traveller is into. Used to explain why a local is a match, and
    // shown on the profile.
    interests: { type: [String], default: [] },

    // Saved tours and saved locals, so the bookmark survives a new phone.
    savedTourIds: { type: [String], default: [] },
    savedLocalIds: { type: [String], default: [] },

    // Set once this account has published a "meet a local" profile.
    localId: { type: String, default: null },

    // Identity is not checked yet, so this stays false and the app says so
    // rather than showing a badge nobody earned.
    isVerified: { type: Boolean, default: false },

    // The paid tier, and the evidence behind it. An account can never put
    // itself on a paid plan — only the admin route can, after a payment has
    // actually arrived, so "paid" here means somebody really paid.
    plan: { type: String, enum: PLANS, default: 'free' },
    planSince: { type: Date, default: null },
    // How it was paid: a transaction id, a receipt number, an invoice. Kept
    // so the record can be traced back to the money.
    planProof: { type: String, default: '' },

    // When the terms and the privacy policy were accepted — the record of
    // informed consent the data protection law asks for.
    acceptedTermsAt: { type: Date, default: null },

    // The guide side of an account. The tour routes copy these into the guide
    // block of every tour they publish.
    bio: { type: String, default: '' },
    languages: { type: [String], default: [] },
    responseTime: { type: String, default: '' },
    yearsOfExperience: { type: Number, default: 0 },
  },
  { timestamps: true, versionKey: false },
);

// What the app is allowed to see: never the hash.
userSchema.methods.toPublic = function toPublic() {
  return {
    id: this._id.toString(),
    name: this.name,
    email: this.email,
    role: this.role,
    interests: this.interests,
    savedTourIds: this.savedTourIds,
    savedLocalIds: this.savedLocalIds,
    localId: this.localId,
    isVerified: this.isVerified,
    plan: this.plan,
    planSince: this.planSince,
    acceptedTermsAt: this.acceptedTermsAt,
    bio: this.bio,
    languages: this.languages,
    responseTime: this.responseTime,
    yearsOfExperience: this.yearsOfExperience,
    memberSince: this.createdAt,
  };
};

export const User = mongoose.model('User', userSchema);
