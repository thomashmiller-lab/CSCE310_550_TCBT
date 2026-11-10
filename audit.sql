-- AUDITED TABLE: hold.
-- Each change records WHAT changed (old and new values), 
-- WHEN (changed_at), and
-- WHO (changed_by = the database user, from USER()).

CREATE TABLE hold_audit (
    audit_id           INTEGER PRIMARY KEY AUTO_INCREMENT,
    hold_id            INTEGER NOT NULL,
    action             ENUM('INSERT','UPDATE','DELETE') NOT NULL,
    old_advisor_id     INTEGER,
    new_advisor_id     INTEGER,
    old_reason         VARCHAR(255),
    new_reason         VARCHAR(255),
    old_placement_date DATE,
    new_placement_date DATE,
    old_resolved_date  DATE,
    new_resolved_date  DATE,
    old_is_active      BOOL,
    new_is_active      BOOL,
    changed_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by         VARCHAR(100) NOT NULL
);

DELIMITER $$

-- Keeps is_active and resolved_date consistent (BEFORE so it can change the row being saved).
CREATE TRIGGER trg_hold_bu_sync_dates
BEFORE UPDATE ON hold
FOR EACH ROW
BEGIN
    IF NEW.is_active = 0 AND OLD.is_active = 1 AND NEW.resolved_date IS NULL THEN
        SET NEW.resolved_date = CURDATE();
    END IF;
    IF NEW.is_active = 1 THEN
        SET NEW.resolved_date = NULL;
    END IF;
    IF NEW.resolved_date IS NOT NULL AND NEW.resolved_date < NEW.placement_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'resolved_date cannot be before placement_date.';
    END IF;
END$$

CREATE TRIGGER trg_hold_ai_audit
AFTER INSERT ON hold
FOR EACH ROW
BEGIN
    INSERT INTO hold_audit (hold_id, action,
                            new_advisor_id, new_reason, new_placement_date, new_resolved_date, new_is_active,
                            changed_by)
    VALUES (NEW.id, 'INSERT',
            NEW.advisor_id, NEW.reason, NEW.placement_date, NEW.resolved_date, NEW.is_active,
            USER());
END$$

CREATE TRIGGER trg_hold_au_audit
AFTER UPDATE ON hold
FOR EACH ROW
BEGIN
    INSERT INTO hold_audit (hold_id, action,
                            old_advisor_id, new_advisor_id,
                            old_reason, new_reason,
                            old_placement_date, new_placement_date,
                            old_resolved_date, new_resolved_date,
                            old_is_active, new_is_active,
                            changed_by)
    VALUES (NEW.id, 'UPDATE',
            OLD.advisor_id, NEW.advisor_id,
            OLD.reason, NEW.reason,
            OLD.placement_date, NEW.placement_date,
            OLD.resolved_date, NEW.resolved_date,
            OLD.is_active, NEW.is_active,
            USER());
END$$

CREATE TRIGGER trg_hold_ad_audit
AFTER DELETE ON hold
FOR EACH ROW
BEGIN
    INSERT INTO hold_audit (hold_id, action,
                            old_advisor_id, old_reason, old_placement_date, old_resolved_date, old_is_active,
                            changed_by)
    VALUES (OLD.id, 'DELETE',
            OLD.advisor_id, OLD.reason, OLD.placement_date, OLD.resolved_date, OLD.is_active,
            USER());
END$$

DELIMITER ;

-- DEMONSTRATION:
START TRANSACTION;

-- BEFORE
SELECT id, student_id, resolved_date, is_active FROM hold WHERE id = 2;
SELECT COUNT(*) AS audit_rows_before FROM hold_audit;

-- Lift hold 2 WITHOUT giving a date: the sync trigger fills resolved_date with today.
UPDATE hold SET is_active = 0 WHERE id = 2;

-- AFTER: the hold row, and the audit row with old/new values, time and database user
SELECT id, student_id, resolved_date, is_active FROM hold WHERE id = 2;
SELECT audit_id, hold_id, action, old_is_active, new_is_active,
       old_resolved_date, new_resolved_date, changed_at, changed_by
FROM hold_audit;

-- Sync trigger rejecting a bad date
-- This is the line that causes an error so it's commented out and will be run manually during the demo
-- UPDATE hold SET is_active = 0, resolved_date = '2020-01-01' WHERE id = 3;

ROLLBACK;
