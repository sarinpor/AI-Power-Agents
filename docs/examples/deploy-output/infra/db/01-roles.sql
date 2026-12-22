-- Source: ARCHITECTURE section 6 (audit table: runtime role has INSERT and SELECT only; a trigger rejects UPDATE and DELETE),
--         ADR-008 (separate retention role), ADR-012 (dedicated migration role), ADR-004 (btree_gist),
--         T-006 (audit altered or deleted), T-028 (application account can alter schema or audit data), checklist A (database roles)
-- PROVISIONAL: ADR-008 Proposed
-- PROVISIONAL: ADR-012 Proposed
-- PROVISIONAL: ADR-004 Proposed
-- PROVISIONAL: ADR-009 Proposed — blocked by Q-025   (table user_profile exists only if Q-025 = A; its grants are commented out)
-- NOT RUN, NOT VALIDATED: psql is not installed and no database exists. Do not run before docs/deployment/DEPLOY-PLAN.md
-- manual prerequisites P-05 and P-06 are done.
--
-- WHO RUNS IT: a member of the Entra group configured as the database administrator (db_entra_admin_*), connected to database
-- roombooking, once per environment, after the application's FIRST schema migration has created the tables (the repository has
-- no schema or migration yet: AQ-014). Names of tables are those of ARCHITECTURE section 6.
--
-- ROLES (names are proposals):
--   db_runtime    used by the web app and the in-app release job (DML only; cannot change schema; cannot change audit data)
--   db_migration  used only by the pipeline migration step (owns schema changes)
--   db_retention  used only by the purge (deletes expired bookings; audit purge stays unused until Q-015)
-- The Entra principals (managed identities from infra outputs runtime_identity_name, migration_identity_name) are mapped to these
-- roles in step 3, with the function documented for Entra authentication on Azure Database for PostgreSQL. PIN BEFORE FIRST RUN:
-- confirm the exact function name and arguments in the platform documentation (plan section 11, item DB-1).

-- 1. Extension required by the exclusion constraint (ADR-004, TC-009). Allow-listed by the server parameter azure.extensions.
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- 2. Group roles (no login, no password: password authentication is disabled on the server).
CREATE ROLE db_runtime   NOLOGIN;
CREATE ROLE db_migration NOLOGIN;
CREATE ROLE db_retention NOLOGIN;

-- 3. Map the managed identities to the group roles. <<owner to run after reading the platform documentation>>
--    Example shape only, NOT verified:
--    SELECT * FROM pgaadauth_create_principal('<runtime_identity_name output>', false, false);
--    GRANT db_runtime TO "<runtime_identity_name output>";
--    (repeat for the migration identity -> db_migration; the retention job uses db_retention only if the SA separates it, AQ-014)

-- 4. Schema ownership: the migration role creates and changes objects; nobody else can.
GRANT USAGE, CREATE ON SCHEMA public TO db_migration;
REVOKE CREATE ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO db_runtime, db_retention;

-- 5. Runtime role: data changes on business tables, append-only on audit (T-006, T-028).
GRANT SELECT, INSERT, UPDATE ON rooms    TO db_runtime;           -- FR-005: create, edit, deactivate (no delete)
GRANT SELECT, INSERT, UPDATE ON bookings TO db_runtime;           -- FR-002..004; status changes by the release job
GRANT SELECT, INSERT         ON audit_entries TO db_runtime;      -- NFR-SEC-004: INSERT and SELECT only
-- GRANT SELECT, INSERT, UPDATE ON user_profile TO db_runtime;    -- only if Q-025 = A (ADR-009)
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO db_runtime;
REVOKE UPDATE, DELETE, TRUNCATE ON audit_entries FROM db_runtime;   -- explicit; the trigger from the migration is the second layer

-- 6. Retention role: may delete expired bookings and nothing else (DATA-001, T-014). No audit privileges until Q-015.
GRANT SELECT, DELETE ON bookings TO db_retention;
GRANT SELECT, INSERT ON audit_entries TO db_retention;            -- the purge writes its own audit entry as SYSTEM (ARCHITECTURE section 8.4)

-- 7. Defaults so that objects created later by the migration role are not writable by the runtime role by accident.
ALTER DEFAULT PRIVILEGES FOR ROLE db_migration IN SCHEMA public REVOKE ALL ON TABLES FROM PUBLIC;
