-- Source: checklist section C (NFR audit: "test that runtime role can't update/delete audit rows"), T-006, T-028, NFR-SEC-004, DoD-03
-- PROVISIONAL: ADR-008 Proposed
-- PROVISIONAL: ADR-012 Proposed
-- NOT RUN: no database exists and psql is not installed. Intended to run in the TEST environment after 01-roles.sql and the first
-- migration, connected as the runtime identity. Each statement must FAIL with "permission denied" (or the audit trigger error);
-- a statement that succeeds is a failed gate. Wrap each in its own transaction and roll back.

BEGIN; UPDATE audit_entries SET entity_type = entity_type WHERE false; ROLLBACK;     -- expect: permission denied
BEGIN; DELETE FROM audit_entries WHERE false; ROLLBACK;                              -- expect: permission denied
BEGIN; TRUNCATE audit_entries; ROLLBACK;                                             -- expect: permission denied
BEGIN; CREATE TABLE should_fail (id int); ROLLBACK;                                  -- expect: permission denied (no DDL, T-028)
BEGIN; ALTER TABLE bookings ADD COLUMN should_fail int; ROLLBACK;                    -- expect: must be owner / permission denied
BEGIN; DELETE FROM bookings WHERE false; ROLLBACK;                                   -- expect: permission denied (retention role only)
SELECT 1 FROM audit_entries LIMIT 1;                                                  -- expect: succeeds (SELECT is allowed)
