-- BUSINESS RULE (Phase 1 "rules we can't draw" #3 and #4): every student whose two-year waiver
--   window has ended without meeting the mastery grade for their major in all three content
--   areas must have a hold. An advisor places these by hand today, and student 14 slipped through
--   (see stakeholder query SQ3). 
--   WHY A PROCEDURE: it must read several tables, decide per student, pick the right advisor, 
--   and insert many rows in one repeatable step, which a trigger or constraint cannot do.
--
-- sp_place_deadline_holds(p_as_of, p_default_advisor_id, OUT p_holds_placed)
--
-- PRE-CONDITIONS
--   * p_as_of is not NULL (the date used to decide whether a waiver has expired)
--   * p_default_advisor_id exists in advisor (used when a student has no advising notes)
--   * views.sql has been run (v_tsi_compliance exists)
-- POST-CONDITIONS
--   * every student with unmet requirements, waiver_expires < p_as_of and no active hold now has
--     exactly one new active hold dated p_as_of, assigned to the advisor who wrote their most
--     recent note (or the default advisor)
--   * students who are compliant, still inside their window, or already have an active hold
--     are untouched, so running the procedure twice places 0 holds the second time
--   * p_holds_placed = number of holds inserted
--   * the hold triggers still fire, so each new hold is written to hold_audit
-- INTERNAL LOGIC
--   1. validate the inputs and stop with an error if they are bad
--   2. collect the overdue students from v_tsi_compliance into a temporary table
--   3. insert one hold per student, with a reason that lists the open content areas
--   4. report how many rows were inserted

DELIMITER $$

CREATE PROCEDURE sp_place_deadline_holds(
    IN  p_as_of DATE,
    IN  p_default_advisor_id INT,
    OUT p_holds_placed INT)
BEGIN
    IF p_as_of IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'p_as_of is required.';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM advisor WHERE id = p_default_advisor_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Default advisor does not exist.';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_overdue;
    CREATE TEMPORARY TABLE tmp_overdue AS
        SELECT v.student_id, v.waiver_expires, v.open_areas,
               COALESCE((SELECT n.advisor_id
                         FROM advising_notes n
                         WHERE n.student_id = v.student_id
                         ORDER BY n.creation_time DESC, n.id DESC
                         LIMIT 1),
                        p_default_advisor_id) AS advisor_id
        FROM v_tsi_compliance v
        WHERE v.areas_not_met > 0
          AND v.waiver_expires < p_as_of
          AND v.active_holds = 0;

    INSERT INTO hold (student_id, advisor_id, reason, placement_date, is_active)
    SELECT student_id, advisor_id,
           CONCAT('Two-year TSI waiver window ended on ', waiver_expires,
                  '. Open areas: ', open_areas, '.'),
           p_as_of, 1
    FROM tmp_overdue;

    SET p_holds_placed = ROW_COUNT();

    DROP TEMPORARY TABLE tmp_overdue;
END$$

DELIMITER ;

-- DEMONSTRATION
START TRANSACTION;

SELECT COUNT(*) AS active_holds_before FROM hold WHERE is_active = 1;      -- expected 4

CALL sp_place_deadline_holds('2025-12-12', 1, @placed);
SELECT @placed AS holds_placed;                                           -- expected 1 (student 14)

SELECT h.id, s.name, a.name AS advisor, h.placement_date, h.reason
FROM hold h
JOIN student s ON h.student_id = s.id
JOIN advisor a ON h.advisor_id = a.id
WHERE h.student_id = 14;

CALL sp_place_deadline_holds('2025-12-12', 1, @placed);
SELECT @placed AS holds_placed_second_run;                                -- expected 0

ROLLBACK;
