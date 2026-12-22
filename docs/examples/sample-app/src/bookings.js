'use strict';

const { overlaps, minutesBetween } = require('./time');
const { writeAudit } = require('./audit');
const { isActive } = require('./search');
const { scheduleReminder } = require('./reminders');

const MAX_BOOKING_HOURS = 4; // BRL-001

class BookingError extends Error {
  constructor(message, status = 400) {
    super(message);
    this.status = status;
  }
}

// US-002 / FR-002
function createBooking(store, actor, { roomId, employeeId, start, end }, now) {
  if (employeeId !== actor.id) {
    throw new BookingError('You can only book rooms for yourself', 403);
  }
  if (end <= start) {
    throw new BookingError('End time must be after start time');
  }
  const hours = minutesBetween(start, end) / 60;
  if (hours > MAX_BOOKING_HOURS) {
    throw new BookingError(`A booking cannot exceed ${MAX_BOOKING_HOURS} hours`);
  }
  const clash = store.bookings.find(
    (b) => b.roomId === roomId && isActive(b) && overlaps(b.start, b.end, start, end)
  );
  if (clash) {
    throw new BookingError('The room is already booked for this time', 409);
  }

  const booking = {
    id: store.nextId++,
    roomId,
    employeeId,
    start,
    end,
    status: 'Confirmed',
    checkedInAt: null,
  };
  store.bookings.push(booking);
  writeAudit(store, { user: actor.id, action: 'create', entity: 'booking', before: null, after: { ...booking }, at: now });
  scheduleReminder(store, booking);
  return booking;
}

const CANCEL_CUTOFF_MINUTES = 15; // BRL-003

// US-003 / FR-003
function cancelBooking(store, actor, bookingId, now) {
  const booking = store.bookings.find((b) => b.id === bookingId);
  if (!booking) {
    throw new BookingError('Booking not found', 404);
  }
  if (now >= booking.start) {
    throw new BookingError('The booking has already started');
  }
  if (minutesBetween(now, booking.start) < CANCEL_CUTOFF_MINUTES) {
    throw new BookingError(`Cancellation closes ${CANCEL_CUTOFF_MINUTES} minutes before the start time`);
  }
  booking.status = 'Cancelled';
  return booking;
}

// Weekly repeat of the same slot
function createRecurringBooking(store, actor, input, weeks, now) {
  const created = [];
  for (let i = 0; i < weeks; i++) {
    const shift = i * 7 * 24 * 60 * 60000;
    created.push(createBooking(store, actor, {
      ...input,
      start: new Date(input.start.getTime() + shift),
      end: new Date(input.end.getTime() + shift),
    }, now));
  }
  return created;
}

const CHECKIN_OPENS_MINUTES_BEFORE = 10;
const CHECKIN_GRACE_MINUTES = 15; // BRL-004

function checkIn(store, actor, bookingId, now) {
  const booking = store.bookings.find((b) => b.id === bookingId);
  if (!booking) {
    throw new BookingError('Booking not found', 404);
  }
  if (booking.employeeId !== actor.id) {
    throw new BookingError('You can only check in to your own booking', 403);
  }
  const opens = booking.start.getTime() - CHECKIN_OPENS_MINUTES_BEFORE * 60000;
  const closes = booking.start.getTime() + CHECKIN_GRACE_MINUTES * 60000;
  if (now.getTime() < opens || now.getTime() > closes) {
    throw new BookingError('Check-in is not open for this booking');
  }
  const before = { ...booking };
  booking.status = 'CheckedIn';
  booking.checkedInAt = now;
  writeAudit(store, { user: actor.id, action: 'check-in', entity: 'booking', before, after: { ...booking }, at: now });
  return booking;
}

module.exports = {
  createBooking,
  cancelBooking,
  createRecurringBooking,
  checkIn,
  BookingError,
  MAX_BOOKING_HOURS,
  CANCEL_CUTOFF_MINUTES,
};
