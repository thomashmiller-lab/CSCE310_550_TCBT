-- =====================================================================
-- test_users.sql  (Phase 3, test accounts for login)        OWNER: Jackson
--
-- Load as a local MySQL admin AFTER db_schema.sql and data.sql:
--   mysql -u <admin> -p tcb_phase2 < db/test_users.sql
-- (The app accounts cannot insert into `user`, by design.)
--
-- One or more users per application role (see src/roles.js):
--   role 'coord'  -> TSI coordinator
--   role 'desk'   -> hold desk student worker
-- Both role names fit the user.role varchar(8) column.
--
-- Only bcrypt HASHES are stored here, never plaintext passwords. Make each hash with:
--   node scripts/hash-password.js "a-throwaway-test-password"
-- and paste the printed value ($2b$10$...) in place of the placeholder below.
--
-- id is AUTO_INCREMENT, so it is left out (existing users use 1 to 25).
-- These users need no rows in `student` or `advisor`.
-- The Phase 2 users keep their placeholder hashes and cannot log in; that is fine for the demo.
-- Emails must be unique (user.email is UNIQUE).
-- =====================================================================

INSERT INTO `user` (`email`, `password_hash`, `role`) VALUES
  ('coord1@tamu.edu', '$2b$10$AeBQpEbKKVgCXmH23ToIBONO5EjUrPchxaY3q1vj28bVIvt7ByyMa', 'coord'),
  ('coord2@tamu.edu', '$2b$10$AeBQpEbKKVgCXmH23ToIBONO5EjUrPchxaY3q1vj28bVIvt7ByyMa', 'coord'),
  ('desk1@tamu.edu',  '$2b$10$Zzg5cwBv1cvEwis4Guoiye1ZcAgz8RhoE/TSfCY6raWGcidXmFntu', 'desk'),
  ('desk2@tamu.edu',  '$2b$10$Zzg5cwBv1cvEwis4Guoiye1ZcAgz8RhoE/TSfCY6raWGcidXmFntu', 'desk');

-- Check (should show 4 rows with the right roles):
SELECT id, email, role, LEFT(password_hash, 7) AS hash_prefix
FROM `user`
WHERE role IN ('coord', 'desk');