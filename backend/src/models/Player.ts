import mongoose, { Document, Schema } from 'mongoose';

export interface IRating {
  technique: number;
  physique: number;
  mentality: number;
  tactics: number;
  overall: number;
  matchId?: string;
  ratedAt: Date;
  ratedBy?: string;
}

export interface IPlayer extends Document {
  userId: mongoose.Types.ObjectId;
  displayName: string;
  position: string;
  age: number;
  height?: number;
  weight?: number;
  ratings: IRating[];
  averageRating: number;
  createdAt: Date;
  updatedAt: Date;
}

const ratingSchema = new Schema<IRating>(
  {
    technique: { type: Number, required: true, min: 0, max: 10 },
    physique: { type: Number, required: true, min: 0, max: 10 },
    mentality: { type: Number, required: true, min: 0, max: 10 },
    tactics: { type: Number, required: true, min: 0, max: 10 },
    overall: { type: Number, required: true, min: 0, max: 10 },
    matchId: { type: String },
    ratedAt: { type: Date, default: Date.now },
    ratedBy: { type: String },
  },
  { _id: false }
);

const playerSchema = new Schema<IPlayer>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true, unique: true },
    displayName: { type: String, required: true },
    position: { type: String, required: true },
    age: { type: Number, required: true, min: 1, max: 99 },
    height: { type: Number },
    weight: { type: Number },
    ratings: { type: [ratingSchema], default: [] },
    averageRating: { type: Number, default: 0 },
  },
  { timestamps: true }
);

playerSchema.index({ displayName: 'text', position: 'text' });

export const Player = mongoose.model<IPlayer>('Player', playerSchema);
