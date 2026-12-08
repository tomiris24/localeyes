import { Router } from 'express';

import { requireUser } from '../auth.js';
import { Booking, BOOKING_STATUS } from '../models/booking.js';
import { Tour } from '../models/tour.js';

export const bookingsRouter = Router();

// What the cart sends: one request per tour in it. The price and the title
// are read from the tour here, so the phone cannot name its own price.
bookingsRouter.post('/', requireUser, async (req, res) => {
  const items = Array.isArray(req.body?.items) ? req.body.items : [];
  if (items.length === 0) {
    return res.status(400).json({ error: 'The cart is empty' });
  }

  const bookings = [];
  for (const item of items) {
    const tour = await Tour.findOne({ id: item?.tourId }).lean();
    if (!tour) {
      return res.status(404).json({ error: `No tour with id ${item?.tourId}` });
    }

    // A guide booking their own tour would earn themselves the right to
    // review it, which is the one thing a rating here may never be.
    if (tour.ownerId && tour.ownerId === req.user.id) {
      return res.status(403).json({
        error: 'This is your own tour',
        code: 'own_tour',
      });
    }

    // The group size on the card is a promise, so the server holds it.
    const maxGuests = Number(tour.maxGuests) || 8;
    const guests = Math.max(1, Number(item?.guests) || 1);
    if (guests > maxGuests) {
      return res.status(400).json({
        error: `This tour takes at most ${maxGuests} people`,
        code: 'too_many_guests',
      });
    }

    // And so is the calendar: a date the guide never published is not a date.
    const dates = Array.isArray(tour.availableDates) ? tour.availableDates : [];
    const date = item?.date ?? dates[0] ?? '';
    if (dates.length > 0 && !dates.includes(date)) {
      return res.status(400).json({
        error: 'Pick one of the dates the guide published',
        code: 'date_not_offered',
      });
    }

    bookings.push({
      tourId: tour.id,
      tourTitle: tour.title,
      ownerId: tour.ownerId ?? null,
      travellerId: req.user.id,
      travellerName: req.user.name,
      date,
      guests,
      pricePerPerson: tour.pricePerPerson,
      total: tour.pricePerPerson * guests,
    });
  }

  const created = await Booking.insertMany(bookings);
  res.status(201).json(created.map((booking) => booking.toObject()));
});

// The traveller calls their own request off. The guide's answer is a
// separate route below: neither side can set the other's status.
bookingsRouter.delete('/:id', requireUser, async (req, res) => {
  const booking = await Booking.findById(req.params.id).catch(() => null);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });
  if (booking.travellerId !== req.user.id) {
    return res.status(403).json({ error: 'That booking is not yours' });
  }
  // Only a request still in play can be called off: a declined one is the
  // guide's answer, and a cancelled one is already this.
  if (booking.status !== 'pending' && booking.status !== 'confirmed') {
    return res.status(409).json({
      error: booking.status === 'cancelled'
        ? 'It is already cancelled'
        : 'The guide has already declined this one',
    });
  }

  booking.status = 'cancelled';
  await booking.save();
  return res.json(booking.toObject());
});

// The guide answers. Only the guide whose tour it is may.
bookingsRouter.patch('/:id', requireUser, async (req, res) => {
  const { status } = req.body ?? {};
  if (!['confirmed', 'declined'].includes(status)) {
    return res.status(400).json({ error: 'A guide confirms or declines' });
  }

  const booking = await Booking.findById(req.params.id);
  if (!booking) return res.status(404).json({ error: 'Booking not found' });
  if (!booking.ownerId || booking.ownerId !== req.user.id) {
    return res.status(403).json({ error: 'This booking is for another guide' });
  }
  // A guide answers a request once. Without this a cancelled or declined
  // booking could be moved back to confirmed, which would hand it a review.
  if (booking.status !== 'pending') {
    return res.status(409).json({
      error: `This request is already ${booking.status}`,
      code: 'already_answered',
    });
  }

  booking.status = status;
  await booking.save();
  res.json(booking.toObject());
});
