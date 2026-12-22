'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { createStore, addRoom } = require('../src/store');
const { createBooking, cancelBooking } = require('../src/bookings');
const { searchRooms } = require('../src/search');
const { at } = require('../src/time');

const E1001 = { id: 'E1001', role: 'Employee' };

function seedWithBooking(start, end) {
  const store = createStore();
  addRoom(store, { id: 'Orchid', capacity: 8 });
  const booking = createBooking(store, E1001, {
    roomId: 'Orchid', employeeId: 'E1001', start: at(start), end: at(end),
  }, at('2026-12-01 09:00'));
  return { store, booking };
}

test('[TC-011] cancels a future booking and frees the room', () => {
  const { store, booking } = seedWithBooking('2026-12-15 14:00', '2026-12-15 15:00');
  cancelBooking(store, E1001, booking.id, at('2026-12-13 09:00'));
  assert.equal(booking.status, 'Cancelled');
  const free = searchRooms(store, { start: at('2026-12-15 14:00'), end: at('2026-12-15 15:00'), minCapacity: 1 });
  assert.ok(free.includes('Orchid'));
});

test('[TC-012] rejects cancellation after the 30-minute cut-off', () => {
  const { store, booking } = seedWithBooking('2026-12-15 14:00', '2026-12-15 15:00');
  assert.throws(
    () => cancelBooking(store, E1001, booking.id, at('2026-12-15 13:31')),
    /30 minutes before the start time/
  );
  assert.equal(booking.status, 'Confirmed');
});

test('[TC-013] rejects cancellation once the booking has started', () => {
  const { store, booking } = seedWithBooking('2026-12-15 10:00', '2026-12-15 11:00');
  assert.throws(() => cancelBooking(store, E1001, booking.id, at('2026-12-15 10:20')));
  assert.equal(booking.status, 'Confirmed');
});

test('[TC-049] allows cancellation exactly 30 minutes before start', () => {
  const { store, booking } = seedWithBooking('2026-12-15 14:00', '2026-12-15 15:00');
  cancelBooking(store, E1001, booking.id, at('2026-12-15 13:30'));
  assert.equal(booking.status, 'Cancelled');
});

test('cancelled booking no longer blocks a new booking', () => {
  const { store, booking } = seedWithBooking('2026-12-15 14:00', '2026-12-15 15:00');
  cancelBooking(store, E1001, booking.id, at('2026-12-13 09:00'));
  const again = createBooking(store, E1001, {
    roomId: 'Orchid', employeeId: 'E1001', start: at('2026-12-15 14:00'), end: at('2026-12-15 15:00'),
  }, at('2026-12-13 09:05'));
  assert.equal(again.status, 'Confirmed');
});
