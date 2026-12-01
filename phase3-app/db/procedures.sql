-- =====================================================================
-- procedures.sql  (Phase 3, writes go through stored procedures)     OWNER: Ethan Dominguez
-- TEMPLATE: write each CREATE PROCEDURE yourselves. Each block says what the app expects.
-- Run after schema, data, views, triggers and audit. The Phase 2 procedure sp_place_deadline_holds
-- already exists; you do not need to rewrite it.
-- Use the Phase 2 stored_procedure.sql header as the model for documenting each procedure:
-- pre-conditions, post-conditions, internal logic.
-- SQL SECURITY: DEFINER for all five
-- =====================================================================
--
-- ---------------------------------------------------------------------
-- sp_auth_lookup(email)                        called by: login (src/auth.js)
--   Must return exactly ONE row with: id, email, password_hash, role (from the user table).
--   Why return only those columns and not the whole row? (least privilege; write the answer in the report)
--   What should it return for an email that does not exist?  (src/auth.js treats "no row" as unknown user)
--   TODO: write it.
--
DELIMITER $$
CREATE PROCEDURE sp_auth_lookup(IN in_email VARCHAR(100))
BEGIN
    SELECT id, email, password_hash, `role` FROM user
    WHERE email = in_email;
END$$
DELIMITER ;
-- sp_lift_hold(hold_id, resolved_date)         called by: POST /api/holds/:id/lift
--   Lifts a hold. resolved_date may be NULL, meaning "today".
--   Think: the Phase 2 triggers already keep is_active/resolved_date consistent and write the audit row.
--   What does the procedure still need to do or check itself? (for example, what if the hold is already lifted?)
--   TODO: write it.
--
DELIMITER $$
CREATE PROCEDURE sp_lift_hold(
    IN in_id integer,
    IN in_date date)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM hold WHERE id = in_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hold not found';
    END IF;
    IF EXISTS (SELECT 1 FROM hold WHERE id = in_id AND is_active = false) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Hold already resolved';
    END IF;
    
    UPDATE hold
    SET is_active = false, resolved_date = in_date
    WHERE id = in_id AND is_active = true;
END$$
DELIMITER ;
-- sp_add_advising_note(student_id, advisor_id, note_text)     called by: POST /api/notes
--   Inserts a note. Who sets creation_time: the caller or the procedure?
--   A student_id or advisor_id that does not exist must end in a foreign key error (this is a demo case).
--   TODO: write it.
--
DELIMITER $$
CREATE PROCEDURE sp_add_advising_note(
    IN in_stu_id integer,
    IN in_adv_id integer,
    IN in_note VARCHAR(500))
BEGIN
    INSERT INTO advising_notes (student_id, advisor_id, note_text, creation_time)
    VALUES (in_stu_id, in_adv_id, in_note, CURRENT_TIMESTAMP);
END$$
DELIMITER ;
-- sp_create_student(user_id, name, major_id, enrollment)      called by: POST /api/students
--   Inserts a student. Reusing a user_id that already has a student must end in a unique error (demo case).
--   TODO: write it.
--
DELIMITER $$
CREATE PROCEDURE sp_create_student(
    IN in_usr_id integer,
    IN in_name VARCHAR(50),
    IN in_mjr_id integer,
    IN in_roll date)
BEGIN
    INSERT INTO student (user_id, `name`, major_id, enrollment)
    VALUES (in_usr_id, in_name, in_mjr_id, in_roll);
END$$
DELIMITER ;
-- sp_change_student_major(student_id, major_id)               called by: PUT /api/students/:id/major
--   Changes student.major_id. Look at how major_history is used in data.sql (old_major, start, end).
--   Decide: what must be recorded in major_history when a major changes, and how do you keep the two
--   tables consistent? (a transaction is likely needed; what happens to the previous open period?)
--   TODO: write it and document the pre-conditions and post-conditions.
DELIMITER $$
CREATE PROCEDURE sp_change_student_major(
    IN in_stu_id integer,
    IN in_mjr_id integer)
BEGIN
    DECLARE strt datetime;
    DECLARE old_mjr integer;
    DECLARE last_end datetime;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM student WHERE id = in_stu_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student does not exist';
    END IF;

    IF EXISTS (SELECT 1 FROM student WHERE id = in_stu_id AND major_id = in_mjr_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Student is already in that major';
    END IF;

    SELECT enrollment, major_id 
    INTO strt, old_mjr 
    FROM student 
    WHERE id = in_stu_id;

    SELECT `end` 
    INTO last_end 
    FROM major_history 
    WHERE student_id = in_stu_id 
    ORDER BY `end` DESC 
    LIMIT 1;

    IF last_end IS NOT NULL THEN
        SET strt = last_end;
    END IF;

    START TRANSACTION;

    INSERT INTO major_history (student_id, old_major, `start`, `end`)
    VALUES (in_stu_id, old_mjr, strt, CURRENT_TIMESTAMP);

    UPDATE student
    SET major_id = in_mjr_id
    WHERE id = in_stu_id;

    COMMIT;
END$$
DELIMITER ;
-- =====================================================================
