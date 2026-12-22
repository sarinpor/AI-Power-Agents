'use strict';

// NFR-SEC-004: user, timestamp, before/after
function writeAudit(store, { user, action, entity, before, after, at }) {
  store.audit.push({ user, action, entity, before, after, at });
}

module.exports = { writeAudit };
