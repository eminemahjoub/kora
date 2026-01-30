import mongoose, { Document, Schema } from 'mongoose';

export interface IMatch {
  opponent?: string;
  date: Date;
  location?: string;
  result?: string;
  playerIds: mongoose.Types.ObjectId[];
  createdAt?: Date; // set by Mongoose timestamps
}

export interface ITeam extends Document {
  name: string;
  ownerId: mongoose.Types.ObjectId;
  playerIds: mongoose.Types.ObjectId[];
  matches: IMatch[];
  createdAt: Date;
  updatedAt: Date;
}

const matchSchema = new Schema<IMatch>(
  {
    opponent: { type: String },
    date: { type: Date, required: true },
    location: { type: String },
    result: { type: String },
    playerIds: [{ type: Schema.Types.ObjectId, ref: 'Player' }],
  },
  { timestamps: true, _id: true }
);

const teamSchema = new Schema<ITeam>(
  {
    name: { type: String, required: true },
    ownerId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    playerIds: [{ type: Schema.Types.ObjectId, ref: 'Player' }],
    matches: [matchSchema],
  },
  { timestamps: true }
);

teamSchema.index({ ownerId: 1 });
teamSchema.index({ name: 'text' });

export const Team = mongoose.model<ITeam>('Team', teamSchema);
