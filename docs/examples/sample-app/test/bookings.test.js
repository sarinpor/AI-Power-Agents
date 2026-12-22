'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { createStore, addRoom } = require('../src/store');
const { createBooking } = require('../src/bookings');
const { at } = require('../src/time');

const E1001 = { id: 'E1001', role: 'Employee' };
const NOW = at('2026-12-01 09:00');

function seed() {
  const store = createStore();
  addRoom(store, { id: 'Orchid', capacity: 8 });
  addRoom(store, { id: 'Lotus', capacity: 4 });
  return store;
}

test('[TC-005] books an available room', () => {
  const store = seed();
  const booking = createBooking(store, E1001, {
    roomId: 'Orchid', employeeId: 'E1001', start: at('2026-12-15 10:00'), end: at('2026-12-15 11:00'),
  }, NOW);
  assert.ok(booking);
});

test('[TC-006] rejects a booking over the maximum length', () => {
  const store = seed();
  assert.throws(
    () => createBooking(store, E1001, {
      roomId: 'Orchid', employeeId: 'E1001', start: at('2026-12-15 09:00'), end: at('2026-12-15 13:30'),
    }, NOW),
    /cannot exceed/
  );
  assert.equal(store.bookings.length, 0);
});

test('[TC-007] accepts a booking of exactly 3 hours', () => {
  const store = seed();
  const booking = createBooking(store, E1001, {
    roomId: 'Orchid', employeeId: 'E1001', start: at('2026-12-15 09:00'), end: at('2026-12-15 12:00'),
  }, NOW);
  assert.equal(booking.status, 'Confirmed');
});

test('[TC-008] rejects an overlapping booking and keeps the existing one', () => {
  const store = seed();
  const existing = createBooking(store, { id: 'E2002' }, {
    roomId: 'Orchid', employeeId: 'E2002', start: at('2026-12-15 10:00'), end: at('2026-12-15 11:00'),
  }, NOW);
  const before = { ...existing };
  assert.throws(
    () => createBooking(store, E1001, {
      roomId: 'Orchid', employeeId: 'E1001', start: at('2026-12-15 10:30'), end: at('2026-12-15 11:30'),
    }, NOW),
    /already booked/
  );
  assert.equal(store.bookings.length, 1);
  assert.deepEqual(store.bookings[0], before);
});

test('[TC-010] rejects booking on behalf of another employee with 403', () => {
  const store = seed();
  assert.throws(
    () => createBooking(store, E1001, {
      roomId: 'Orchid', employeeId: 'E2002', start: at('2026-12-15 16:00'), end: at('2026-12-15 17:00'),
    }, NOW),
    (err) => err.status === 403
  );
  assert.equal(store.bookings.length, 0);
});
