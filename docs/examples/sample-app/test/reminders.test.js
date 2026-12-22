'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { createStore } = require('../src/store');
const { scheduleReminder } = require('../src/reminders');
const { at } = require('../src/time');

test('[TC-024] schedules an email reminder 15 minutes before the meeting', () => {
  const store = createStore();
  scheduleReminder(store, { id: 1, employeeId: 'E1001', start: at('2026-12-15 10:00') });
  assert.equal(store.reminders.length, 1);
  assert.deepEqual(store.reminders[0].sendAt, at('2026-12-15 09:45'));
});
