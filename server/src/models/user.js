import mongoose from 'mongoose';

const { Schema } = mongoose;

export const ROLES = ['traveller', 'guide'];

// What a guide pays for, from the pricing in the business model: Listed is
// free and keeps the full 15 % take rate, Pro and Studio buy it down.
export const PLANS = ['free', 'pro', 'studio'];

/// One move between tiers. Written whenever a plan changes, never edited.
const planChangeSchema = new Schema(
  {
    from: { type: String, required: true },
    to: { type: String, required: true },
    at: { type: Date, required: true },
    /// When the tier this change bought runs out; null for Listed.
    until: { type: Date, default: null },
    /// The receipt or transaction id the change was made against.
    proof: { type: String, default: '' },
  },
  { _id: false },
);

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
    // A tier is bought for a period and stops on its own. Nothing renews by
    // itself: the guide pays again or falls back to Listed.
    planUntil: { type: Date, default: null },
    // How it was paid: a transaction id, a receipt number, an invoice. Kept
    // so the record can be traced back to the money.
    planProof: { type: String, default: '' },
    // Every move between tiers, kept for good: the current plan alone cannot
    // show that an account was upgraded from Listed after a payment.
    planHistory: { type: [planChangeSchema], default: [] },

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
    planUntil: this.planUntil,
    acceptedTermsAt: this.acceptedTermsAt,
    bio: this.bio,
    languages: this.languages,
    responseTime: this.responseTime,
    yearsOfExperience: this.yearsOfExperience,
    memberSince: this.createdAt,
  };
};

/// Whether a paid tier is still running. An expired tier keeps its name and
/// its receipt — it is a record of a real payment — but stops counting as
/// paying, here and in the admin panel.
userSchema.methods.isPlanActive = function isPlanActive(now = new Date()) {
  if (!this.plan || this.plan === 'free') return false;
  return !this.planUntil || this.planUntil > now;
};

/// Move an account onto a tier and write the move down. The only path to a
/// paid plan: it sets the period and the proof together, so there can be no
/// paid account without a receipt and no receipt without a date it covers.
userSchema.methods.applyPlan = function applyPlan({ plan, proof = '', months = 1 }) {
  const at = new Date();
  const paid = plan !== 'free';
  const change = {
    from: this.plan ?? 'free',
    to: plan,
    at,
    until: paid ? addMonths(at, months) : null,
    proof: paid ? String(proof).trim() : '',
  };

  this.plan = plan;
  this.planSince = paid ? at : null;
  this.planUntil = change.until;
  this.planProof = change.proof;
  this.planHistory.push(change);
  return change;
};

/// The same day of the month, or the last day of a shorter one: a tier
/// bought on 31 January runs to 28 February, not to 3 March.
export function addMonths(date, months) {
  const count = Number.isFinite(months) && months > 0 ? Math.min(Math.trunc(months), 24) : 1;
  const end = new Date(date);
  const day = end.getUTCDate();
  end.setUTCMonth(end.getUTCMonth() + count);
  if (end.getUTCDate() < day) end.setUTCDate(0);
  return end;
}

export const User = mongoose.model('User', userSchema);
