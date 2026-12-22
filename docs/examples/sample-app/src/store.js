'use strict';

function createStore() {
  return { rooms: [], bookings: [], audit: [], reminders: [], nextId: 1 };
}

function addRoom(store, room) {
  const r = { active: true, equipment: [], ...room };
  store.rooms.push(r);
  return r;
}

module.exports = { createStore, addRoom };
