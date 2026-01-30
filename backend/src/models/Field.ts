import mongoose, { Document, Schema } from 'mongoose';

export interface ITimeSlot {
  _id?: mongoose.Types.ObjectId;
  start: Date;
  end: Date;
  bookedBy?: mongoose.Types.ObjectId;
  paid: boolean;
  stripePaymentId?: string;
}

export interface IField extends Document {
  name: string;
  location: string;
  pricePerHour: number;
  currency: string;
  slots: ITimeSlot[];
  createdAt: Date;
  updatedAt: Date;
}

const timeSlotSchema = new Schema<ITimeSlot>(
  {
    start: { type: Date, required: true },
    end: { type: Date, required: true },
    bookedBy: { type: Schema.Types.ObjectId, ref: 'User' },
    paid: { type: Boolean, default: false },
    stripePaymentId: { type: String },
  },
  { _id: true }
);

const fieldSchema = new Schema<IField>(
  {
    name: { type: String, required: true },
    location: { type: String, required: true },
    pricePerHour: { type: Number, required: true, min: 0 },
    currency: { type: String, default: 'eur' },
    slots: [timeSlotSchema],
  },
  { timestamps: true }
);

export const Field = mongoose.model<IField>('Field', fieldSchema);
