-- ============================================================================
-- DEMONSTRATION: Stored Procedure Test Cases
-- ============================================================================
-- SETUP INSTRUCTIONS:
-- 1. Load the six base database files, then procedures.sql, as admin.
-- 2. Except for sp_change_student_major, wrap each test in:
--      START TRANSACTION;
--      ...
--      ROLLBACK;
-- 3. If a call throws an error, execute ROLLBACK; manually before moving on.
-- 4. Run error cases one at a time so you can screenshot each output.
--
-- SCREENSHOT CHECKLIST (Required for Assignment):
--   [ ] Foreign Key Error (1452): sp_add_advising_note with 999 IDs
--   [ ] Unique Constraint Error (1062): sp_create_student duplicate user_id
--   [ ] Trigger Rule Error: sp_lift_hold with resolved_date < placement_date
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. sp_auth_lookup (Read-only; no transaction wrapper needed)
-- ----------------------------------------------------------------------------

-- Test 1.1: Valid existing email
-- Expected: 1 row returning (id, email, password_hash, role)
CALL sp_auth_lookup('jarma.h@tamu.edu');

-- Test 1.2: Non-existent email
-- Expected: 0 rows, no error
CALL sp_auth_lookup('nobody@x.com');

-- Test 1.3: NULL input
-- Expected: 0 rows, no error
CALL sp_auth_lookup(NULL);


-- ----------------------------------------------------------------------------
-- 2. sp_lift_hold
-- ----------------------------------------------------------------------------

-- Test 2.1: Valid lift with explicit resolved_date
-- Expected: Succeeds; hold 2 shows resolved_date = '2025-12-10' and is_active = 0;
--           one UPDATE row appears in hold_audit.
START TRANSACTION;
CALL sp_lift_hold(2, '2025-12-10');
SELECT * FROM hold WHERE id = 2;
SELECT * FROM hold_audit;
ROLLBACK;

-- Test 2.2: Valid lift with NULL date (trigger auto-fills today's date)
-- Expected: Succeeds; hold 3 shows resolved_date = today and is_active = 0;
--           one UPDATE row appears in hold_audit.
START TRANSACTION;
CALL sp_lift_hold(3, NULL);
SELECT * FROM hold WHERE id = 3;
SELECT * FROM hold_audit;
ROLLBACK;

-- Test 2.3: Non-existent hold ID (Error case - run individually)
-- Expected: Error "Hold not found"
START TRANSACTION;
CALL sp_lift_hold(99, NULL);
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;

-- Test 2.4: Already resolved hold (Error case - run individually)
-- Expected: Error "Hold already resolved" (hold 1 is already lifted)
START TRANSACTION;
CALL sp_lift_hold(1, NULL);
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;

-- Test 2.5: Trigger rule violation - resolved_date before placement_date
-- [ASSIGNMENT SCREENSHOT: Trigger Rule] (Error case - run individually)
-- Expected: Error from trigger: "resolved_date cannot be before placement_date."
START TRANSACTION;
CALL sp_lift_hold(2, '2020-01-01');
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;


-- ----------------------------------------------------------------------------
-- 3. sp_add_advising_note
-- ----------------------------------------------------------------------------

-- Test 3.1: Valid advising note insertion
-- Expected: Succeeds; latest note for student 1 is returned with non-NULL creation_time.
START TRANSACTION;
CALL sp_add_advising_note(1, 1, 'test note');
SELECT * FROM advising_notes WHERE student_id = 1 ORDER BY id DESC LIMIT 1;
ROLLBACK;

-- Test 3.2: Invalid student_id foreign key
-- [ASSIGNMENT SCREENSHOT: Foreign Key] (Error case - run individually)
-- Expected: Error 1452 (foreign key constraint fails)
START TRANSACTION;
CALL sp_add_advising_note(999, 1, 'test');
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;

-- Test 3.3: Invalid advisor_id foreign key
-- [ASSIGNMENT SCREENSHOT: Foreign Key] (Error case - run individually)
-- Expected: Error 1452 (foreign key constraint fails)
START TRANSACTION;
CALL sp_add_advising_note(1, 999, 'test');
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;

-- Test 3.4: NULL note content (Error case - run individually)
-- Expected: Error 1048 (column cannot be NULL) or custom validation message
START TRANSACTION;
CALL sp_add_advising_note(1, 1, NULL);
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;


-- ----------------------------------------------------------------------------
-- 4. sp_create_student
-- ----------------------------------------------------------------------------

-- Test 4.1: Valid student creation using a fresh throwaway user
-- Expected: Succeeds; SELECT on student WHERE user_id = @new_user_id shows the new row.
START TRANSACTION;
INSERT INTO `user` (email, password_hash, role)
VALUES ('throwaway_test_student@tamu.edu', 'placeholder_hash', 'student');
SET @new_user_id = LAST_INSERT_ID();

CALL sp_create_student(@new_user_id, 'Test Student', 1, '2025-01-15');
SELECT * FROM student WHERE user_id = @new_user_id;
ROLLBACK;

-- Test 4.2: Duplicate user_id (user 1 already has a student record)
-- [ASSIGNMENT SCREENSHOT: Unique Constraint] (Error case - run individually)
-- Expected: Error 1062 (Duplicate entry / unique constraint violation)
START TRANSACTION;
CALL sp_create_student(1, 'Dup', 1, '2025-01-01');
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;

-- Test 4.3: Invalid major_id foreign key (Error case - run individually)
-- Expected: Error 1452 (foreign key constraint fails)
START TRANSACTION;
INSERT INTO `user` (email, password_hash, role)
VALUES ('throwaway_bad_major@tamu.edu', 'placeholder_hash', 'student');
SET @new_user_id = LAST_INSERT_ID();

CALL sp_create_student(@new_user_id, 'Bad Major Student', 999, '2025-01-15');
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;

-- Test 4.4: Non-existent user_id (Error case - run individually)
-- Expected: Error 1452 (foreign key constraint fails) if relying on FK check,
--           or custom error message if procedure validates user existence/role first.
START TRANSACTION;
CALL sp_create_student(9999, 'No User', 1, '2025-01-15');
-- Run ROLLBACK; manually after capturing screenshot:
ROLLBACK;


-- ----------------------------------------------------------------------------
-- 5. sp_change_student_major
-- ----------------------------------------------------------------------------
-- IMPORTANT: Do NOT wrap these in START TRANSACTION; the procedure manages its
-- own transaction and commits changes directly.
-- Error cases (5.1 - 5.3) are ordered FIRST so they run against clean initial
-- state before tests 5.4 and 5.5 modify data for students 1 and 9.
-- ----------------------------------------------------------------------------

-- Test 5.1: Invalid target major_id (Key FK test - run individually)
-- Expected: Error 1452; no new history row added; student 1 major_id stays 1.
CALL sp_change_student_major(1, 999);
SELECT * FROM major_history WHERE student_id = 1;
SELECT id, major_id FROM student WHERE id = 1;

-- Test 5.2: Student already in target major (Error case - run individually)
-- Expected: Error "Student is already in that major"
CALL sp_change_student_major(1, 1);
SELECT * FROM major_history WHERE student_id = 1;
SELECT id, major_id FROM student WHERE id = 1;

-- Test 5.3: Non-existent student (Error case - run individually)
-- Expected: Error "Student does not exist"
CALL sp_change_student_major(999, 2);
SELECT * FROM major_history WHERE student_id = 999;
SELECT id, major_id FROM student WHERE id = 999;

-- Test 5.4: Valid first major change for Student 1 (no prior history)
-- Expected: New major_history row with old_major = 1, start = '2023-08-28',
--           end = current timestamp; student 1 major_id becomes 2.
CALL sp_change_student_major(1, 2);
SELECT * FROM major_history WHERE student_id = 1;
SELECT id, major_id FROM student WHERE id = 1;

-- Test 5.5: Valid major change for Student 9 (has prior history)
-- Expected: New major_history row with old_major = 1, start = '2025-05-09 00:00:00',
--           end = current timestamp; student 9 major_id becomes 2.
CALL sp_change_student_major(9, 2);
SELECT * FROM major_history WHERE student_id = 9;
SELECT id, major_id FROM student WHERE id = 9;
