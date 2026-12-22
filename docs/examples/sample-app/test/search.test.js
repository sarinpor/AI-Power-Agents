'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { createStore, addRoom } = require('../src/store');
const { searchRooms } = require('../src/search');
const { at } = require('../src/time');

function seed() {
  const store = createStore();
  addRoom(store, { id: 'Orchid', capacity: 8 });
  addRoom(store, { id: 'Lotus', capacity: 4 });
  addRoom(store, { id: 'Jasmine', capacity: 10 });
  return store;
}

test('[TC-001] returns only free rooms with enough capacity', () => {
  const store = seed();
  store.bookings.push({ id: 99, roomId: 'Jasmine', employeeId: 'E2002', start: at('2026-12-15 10:00'), end: at('2026-12-15 11:00'), status: 'Confirmed' });
  const result = searchRooms(store, { start: at('2026-12-15 10:00'), end: at('2026-12-15 11:00'), minCapacity: 6 });
  assert.deepEqual(result, ['Orchid']);
});

test('[TC-002] returns an empty list when no room is large enough', () => {
  const store = seed();
  const result = searchRooms(store, { start: at('2026-12-15 10:00'), end: at('2026-12-15 11:00'), minCapacity: 12 });
  assert.deepEqual(result, []);
});

test('[TC-003] excludes a room with an overlapping booking', () => {
  const store = seed();
  store.bookings.push({ id: 99, roomId: 'Orchid', employeeId: 'E2002', start: at('2026-12-15 10:00'), end: at('2026-12-15 11:00'), status: 'Confirmed' });
  const result = searchRooms(store, { start: at('2026-12-15 10:30'), end: at('2026-12-15 11:30'), minCapacity: 2 });
  assert.ok(!result.includes('Orchid'));
});
