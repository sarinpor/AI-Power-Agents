'use strict';

const { overlaps } = require('./time');

const ACTIVE_STATUSES = ['Confirmed', 'CheckedIn'];

function isActive(booking) {
  return ACTIVE_STATUSES.includes(booking.status);
}

// US-001 / FR-001
function searchRooms(store, { start, end, minCapacity }) {
  return store.rooms
    .filter((room) => room.active && room.capacity >= minCapacity)
    .filter((room) => !store.bookings.some(
      (b) => b.roomId === room.id && isActive(b) && overlaps(b.start, b.end, start, end)
    ))
    .map((room) => room.id);
}

module.exports = { searchRooms, isActive };
