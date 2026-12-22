'use strict';

// Parse 'YYYY-MM-DD HH:MM' as UTC to keep tests independent of the machine time zone.
function at(text) {
  return new Date(text.replace(' ', 'T') + ':00Z');
}

function overlaps(aStart, aEnd, bStart, bEnd) {
  return aStart < bEnd && bStart < aEnd;
}

function minutesBetween(from, to) {
  return (to - from) / 60000;
}

function addMinutes(date, minutes) {
  return new Date(date.getTime() + minutes * 60000);
}

module.exports = { at, overlaps, minutesBetween, addMinutes };
