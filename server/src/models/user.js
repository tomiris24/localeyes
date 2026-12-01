import mongoose from 'mongoose';

const { Schema } = mongoose;

export const ROLES = ['traveller', 'guide'];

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
    acceptedTermsAt: this.acceptedTermsAt,
    bio: this.bio,
    languages: this.languages,
    responseTime: this.responseTime,
    yearsOfExperience: this.yearsOfExperience,
    memberSince: this.createdAt,
  };
};

export const User = mongoose.model('User', userSchema);
