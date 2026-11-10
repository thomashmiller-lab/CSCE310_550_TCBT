-- BUSINESS RULE: a student may have at most ONE active hold at a time.
-- Two triggers enforce it: one when a hold is inserted, one when an old hold is re-activated.
DELIMITER $$

CREATE TRIGGER trg_hold_bi_one_active
BEFORE INSERT ON hold
FOR EACH ROW
BEGIN
    IF NEW.is_active = 1
       AND EXISTS (SELECT 1
                   FROM hold h
                   WHERE h.student_id = NEW.student_id
                     AND h.is_active = 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student already has an active hold; lift it before placing a new one.';
    END IF;
END$$

CREATE TRIGGER trg_hold_bu_one_active
BEFORE UPDATE ON hold
FOR EACH ROW
BEGIN
    IF NEW.is_active = 1
       AND OLD.is_active = 0
       AND EXISTS (SELECT 1
                   FROM hold h
                   WHERE h.student_id = NEW.student_id
                     AND h.is_active = 1
                     AND h.id <> NEW.id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student already has another active hold; cannot re-activate this one.';
    END IF;
END$$

DELIMITER ;


-- DEMONSTRATION
START TRANSACTION;

-- VALID: student 14 has no active hold, so this insert succeeds.
INSERT INTO hold (student_id, advisor_id, reason, placement_date, is_active)
VALUES (14, 2, 'Two-year TSI waiver window ended. Writing not attempted.', '2025-12-12', 1);

SELECT id, student_id, reason, is_active FROM hold WHERE student_id = 14;

-- REJECTED: student 2 already has active hold 2, so the trigger blocks this insert.
INSERT INTO hold (student_id, advisor_id, reason, placement_date, is_active)
VALUES (2, 1, 'Duplicate hold attempt', '2025-12-12', 1);

-- The rejection throws an error, so you need to run this line manually.
ROLLBACK;
