-- =====================================================================
-- privileges.sql  (Phase 3, Layer 1)            OWNER: Jackson
-- TEMPLATE: write the statements yourselves. The comments say WHAT is needed and what to look up.
-- =====================================================================
-- Goal: two restricted MySQL service accounts, each with the LEAST privilege that still works.
--   1. app user     (used by appPool):    reads approved views, executes approved procedures
--   2. report user  (used by reportPool): SELECT on the reporting view(s) only
-- The backend must NEVER connect as root or as an account with broad privileges.
--
-- SECRETS: this file is committed to Git, so do NOT put real passwords here. Use an obvious
-- placeholder (for example CHANGE_ME) and set the real password locally, then put the real value
-- in your private .env file.
--
-- ---------------------------------------------------------------------
-- STEP 1: create the two accounts
--   Look up: CREATE USER ... IDENTIFIED BY ...
--   Decide: which host should they be allowed to connect from? (Why not '%' if you can avoid it?)

DROP USER IF EXISTS 'tcb_app'@'localhost';
DROP USER IF EXISTS 'tcb_report'@'localhost';

-- ---------------------------------------------------------------------
-- Account 1: application user  ->  appPool (APP_DB_USER)
-- Purpose : login lookup, hold-desk reads, and ALL writes (via procedures).
-- Gets    : SELECT on v_hold_desk, EXECUTE on the six approved procedures.
-- Never   : any privilege on a base table, v_tsi_compliance, or anything
--           else. No INSERT/UPDATE/DELETE anywhere, not even on the views.
-- ---------------------------------------------------------------------

CREATE USER 'tcb_app'@'localhost' IDENTIFIED WITH mysql_native_password BY 'CHANGE_ME_app_password';

-- ---------------------------------------------------------------------
-- Account 2: reporting user  ->  reportPool (REPORT_DB_USER)
-- Purpose : the three coordinator reports.
-- Gets    : SELECT on v_tsi_compliance only.
-- Never   : writes, procedures, base tables, v_hold_desk.
-- ---------------------------------------------------------------------

CREATE USER 'tcb_report'@'localhost' IDENTIFIED WITH mysql_native_password BY 'CHANGE_ME_report_password';

--
-- STEP 2: grants for the app user. Work out the minimum from DB_CONTRACT.md and src/server.js:
--   - which VIEW(S) does appPool read?            (look at the SELECT statements in src/server.js)
--   - which PROCEDURES does appPool call?          (look at every CALL in src/auth.js and src/server.js)
--   - does it need any privilege on a base table?  (the assignment says writes go through procedures)
--   Look up: GRANT SELECT ON ... ; GRANT EXECUTE ON PROCEDURE ... ;
--   Think: if procedures run with the DEFINER's rights (SQL SECURITY DEFINER), why can the app user
--   still insert rows without having INSERT on the tables?

GRANT SELECT ON tcb_phase2.v_hold_desk TO 'tcb_app'@'localhost';

GRANT EXECUTE ON PROCEDURE tcb_phase2.sp_auth_lookup            TO 'tcb_app'@'localhost';
GRANT EXECUTE ON PROCEDURE tcb_phase2.sp_lift_hold              TO 'tcb_app'@'localhost';
GRANT EXECUTE ON PROCEDURE tcb_phase2.sp_place_deadline_holds   TO 'tcb_app'@'localhost';
GRANT EXECUTE ON PROCEDURE tcb_phase2.sp_add_advising_note      TO 'tcb_app'@'localhost';
GRANT EXECUTE ON PROCEDURE tcb_phase2.sp_create_student         TO 'tcb_app'@'localhost';
GRANT EXECUTE ON PROCEDURE tcb_phase2.sp_change_student_major   TO 'tcb_app'@'localhost';

-- STEP 3: grants for the report user (SELECT on the reporting view(s) only, nothing else).

GRANT SELECT ON tcb_phase2.v_tsi_compliance TO 'tcb_report'@'localhost';

FLUSH PRIVILEGES;

-- STEP 4: check your work
--   Look up: SHOW GRANTS FOR ...


SHOW GRANTS FOR 'tcb_app'@'localhost';
SHOW GRANTS FOR 'tcb_report'@'localhost';