import { Router, Response } from 'express';
import { Field } from '../models/Field';
import { authMiddleware, AuthRequest } from '../middleware/auth';

const router = Router();

// Lazy-load Stripe so the app runs even if stripe isn't installed
function getStripe(): { paymentIntents: { create: (opts: unknown) => Promise<{ client_secret: string | null }> } } | null {
  try {
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const Stripe = require('stripe');
    return new Stripe(process.env.STRIPE_SECRET_KEY ?? 'sk_test_placeholder', { apiVersion: '2024-11-20.acacia' });
  } catch {
    return null;
  }
}

// GET /fields/bookings/me - current user bookings (must be before /:id)
router.get('/bookings/me', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const fields = await Field.find({ 'slots.bookedBy': req.userId }).lean();
    const bookings: Array<{ fieldName: string; fieldId: string; start: Date; end: Date; paid: boolean }> = [];
    for (const f of fields) {
      const slots = (f.slots ?? []).filter((s: { bookedBy?: unknown }) => String(s.bookedBy) === req.userId);
      for (const s of slots) {
        bookings.push({
          fieldName: f.name,
          fieldId: f._id.toString(),
          start: s.start,
          end: s.end,
          paid: s.paid ?? false,
        });
      }
    }
    bookings.sort((a, b) => new Date(a.start).getTime() - new Date(b.start).getTime());
    res.json(bookings);
  } catch (err) {
    console.error('My bookings error:', err);
    res.status(500).json({ error: 'Failed to get bookings' });
  }
});

// GET /fields - list fields
router.get('/', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const fields = await Field.find().select('name location pricePerHour currency').lean();
    res.json(fields.map((f) => ({ id: f._id, name: f.name, location: f.location, pricePerHour: f.pricePerHour, currency: f.currency })));
  } catch (err) {
    console.error('List fields error:', err);
    res.status(500).json({ error: 'Failed to list fields' });
  }
});

// GET /fields/:id - get field with slots for a date range
router.get('/:id', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { from, to } = req.query;
    const field = await Field.findById(req.params.id).lean();
    if (!field) {
      res.status(404).json({ error: 'Field not found' });
      return;
    }
    let slots = field.slots ?? [];
    if (typeof from === 'string' && typeof to === 'string') {
      const fromDate = new Date(from);
      const toDate = new Date(to);
      slots = slots.filter((s: { start: Date }) => {
        const d = new Date(s.start);
        return d >= fromDate && d <= toDate;
      });
    }
    res.json({
      id: field._id,
      name: field.name,
      location: field.location,
      pricePerHour: field.pricePerHour,
      currency: field.currency,
      slots: slots.map((s) => ({
        id: (s as { _id?: unknown })._id,
        start: s.start,
        end: s.end,
        booked: !!s.bookedBy,
        paid: s.paid ?? false,
      })),
    });
  } catch (err) {
    console.error('Get field error:', err);
    res.status(500).json({ error: 'Failed to get field' });
  }
});

// POST /fields - create field (admin placeholder)
router.post('/', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { name, location, pricePerHour, currency } = req.body;
    if (!name || !location || pricePerHour == null) {
      res.status(400).json({ error: 'name, location and pricePerHour are required' });
      return;
    }
    const field = await Field.create({
      name: name.trim(),
      location: location.trim(),
      pricePerHour: Number(pricePerHour),
      currency: currency ?? 'eur',
      slots: [],
    });
    res.status(201).json({ id: field._id, name: field.name, location: field.location, pricePerHour: field.pricePerHour });
  } catch (err) {
    console.error('Create field error:', err);
    res.status(500).json({ error: 'Failed to create field' });
  }
});

// POST /fields/:id/slots - add a time slot (admin) or book (creates slot + payment intent)
router.post('/:id/slots', authMiddleware, async (req: AuthRequest, res: Response): Promise<void> => {
  try {
    const { start, end, createPaymentIntent } = req.body;
    if (!start || !end) {
      res.status(400).json({ error: 'start and end (ISO date) are required' });
      return;
    }
    const startDate = new Date(start);
    const endDate = new Date(end);
    const field = await Field.findById(req.params.id);
    if (!field) {
      res.status(404).json({ error: 'Field not found' });
      return;
    }
    const hours = (endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60);
    const amountCents = Math.round(field.pricePerHour * hours * 100);

    if (createPaymentIntent && amountCents > 0 && process.env.STRIPE_SECRET_KEY?.startsWith('sk_')) {
      const stripe = getStripe();
      if (stripe) {
        const paymentIntent = await stripe.paymentIntents.create({
          amount: amountCents,
          currency: field.currency ?? 'eur',
          metadata: { fieldId: field._id.toString(), userId: req.userId!, start: start, end: end },
        });
        res.json({
          clientSecret: paymentIntent.client_secret,
          amount: amountCents / 100,
          currency: field.currency,
        });
        return;
      }
    }

    field.slots.push({
      start: startDate,
      end: endDate,
      bookedBy: req.userId as unknown as import('mongoose').Types.ObjectId,
      paid: false,
    });
    await field.save();
    const slot = field.slots[field.slots.length - 1];
    res.status(201).json({
      slotId: slot._id ?? slot.start,
      start: slot.start,
      end: slot.end,
      message: 'Slot reserved. Complete payment in app.',
    });
  } catch (err) {
    console.error('Book slot error:', err);
    res.status(500).json({ error: 'Failed to book slot' });
  }
});

export default router;
