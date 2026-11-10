-- VIEW 1: v_tsi_compliance
-- Intended role : TSI coordinator
-- Task          : see every student's TSI progress on one screen: waiver expiry,
--                 how many content areas are still open, which ones, and whether
--                 a hold is already active, so she knows who to contact or place a hold on.
-- Read-only?    : READ-ONLY. It uses GROUP BY, aggregate functions (SUM, GROUP_CONCAT),
--                 and a subquery in the select list, and MySQL cannot map an update on
--                 any of those columns back to a single base-table row.
CREATE VIEW v_tsi_compliance AS
SELECT s.id AS student_id,
       s.name AS student_name,
       mj.major,
       s.enrollment,
       DATE_ADD(s.enrollment, INTERVAL 2 YEAR) AS waiver_expires,
       SUM(CASE WHEN b.best_grade IS NULL OR b.best_grade < r.grade THEN 1 ELSE 0 END) AS areas_not_met,
       GROUP_CONCAT(CASE WHEN b.best_grade IS NULL OR b.best_grade < r.grade THEN c.subject END) AS open_areas,
       (SELECT COUNT(*) FROM hold h WHERE h.student_id = s.id AND h.is_active = 1) AS active_holds
FROM student s
JOIN major mj       ON mj.id = s.major_id
JOIN requirements r ON r.major_id = s.major_id
JOIN term t         ON t.id = r.term_id
JOIN class c        ON c.id = r.class_id
LEFT JOIN (SELECT student_id, class_id, MAX(grade) AS best_grade
           FROM class_history
           GROUP BY student_id, class_id) b
       ON b.student_id = s.id AND b.class_id = r.class_id
WHERE t.start = (SELECT MAX(t2.start)
                 FROM requirements r2
                 JOIN term t2 ON t2.id = r2.term_id
                 WHERE r2.major_id = r.major_id
                   AND r2.class_id = r.class_id
                   AND t2.start <= s.enrollment)
GROUP BY s.id, s.name, mj.major, s.enrollment;

-- Sample use: students who are not compliant, soonest waiver expiry first
SELECT student_id, student_name, major, waiver_expires, areas_not_met, open_areas, active_holds
FROM v_tsi_compliance
WHERE areas_not_met > 0
ORDER BY waiver_expires, student_id
LIMIT 10;

-- =========================================================
-- VIEW 2: v_hold_desk
-- Intended role : Student worker / hold desk staff
-- Task          : look up a student's hold and lift it once the student is compliant.
-- Hides         : advisor, the student's email, password, major, grades and notes.
-- Updatable?    : UPDATABLE. It is a plain join with no aggregates, DISTINCT or GROUP BY,
--                 and an update only touches columns that come from one base table (hold).
--                 Only reason/is_active/resolved_date are meant to be edited through it.
-- =========================================================
CREATE VIEW v_hold_desk AS
SELECT h.id AS hold_id,
       s.name AS student_name,
       h.reason,
       h.placement_date,
       h.resolved_date,
       h.is_active
FROM hold h
JOIN student s ON h.student_id = s.id;

-- Sample use: all holds
SELECT * FROM v_hold_desk ORDER BY is_active DESC, placement_date, hold_id;

-- Demonstration of a valid update through the view (rolled back so the data stays unchanged):
START TRANSACTION;
SELECT hold_id, student_name, resolved_date, is_active FROM v_hold_desk WHERE hold_id = 2;  -- before
UPDATE v_hold_desk
SET is_active = 0, resolved_date = '2025-12-10'
WHERE hold_id = 2;
SELECT hold_id, student_name, resolved_date, is_active FROM v_hold_desk WHERE hold_id = 2;  -- after
ROLLBACK;
