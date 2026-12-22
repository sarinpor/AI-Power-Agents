'use strict';

const { addMinutes } = require('./time');

const REMINDER_MINUTES_BEFORE = 15;

function scheduleReminder(store, booking) {
  store.reminders.push({
    bookingId: booking.id,
    employeeId: booking.employeeId,
    sendAt: addMinutes(booking.start, -REMINDER_MINUTES_BEFORE),
    channel: 'email',
  });
}

module.exports = { scheduleReminder, REMINDER_MINUTES_BEFORE };
