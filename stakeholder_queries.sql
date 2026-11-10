-- SQ1. TSI non-compliance report
-- Question: Which students are not yet compliant in all three content areas, when does each waiver expire, and has the deadline passed?
-- Role: TSI coordinator (Ms. Harris).
-- Supports: the report she asked for on who is not compliant, so she can decide who to contact, who needs a hold, and who must go to developmental education.
WITH compliance AS (
    -- one row per student per requirement that applies to them
    SELECT s.id AS student_id, s.name AS student_name, s.enrollment, mj.major,
           c.subject, c.course, r.grade AS required_grade, b.best_grade,
           CASE WHEN b.best_grade IS NULL THEN 'NO GRADE YET'
                WHEN b.best_grade >= r.grade THEN 'MET'
                ELSE 'NOT MET' END AS req_status
    FROM student s
    JOIN major mj       ON mj.id = s.major_id
    JOIN requirements r ON r.major_id = s.major_id
    JOIN term t         ON t.id = r.term_id
    JOIN class c        ON c.id = r.class_id
    LEFT JOIN (SELECT student_id, class_id, MAX(grade) AS best_grade
               FROM class_history
               GROUP BY student_id, class_id) b
           ON b.student_id = s.id AND b.class_id = r.class_id
    -- requirement version in force on the student's enrollment date
    WHERE t.start = (SELECT MAX(t2.start)
                     FROM requirements r2
                     JOIN term t2 ON t2.id = r2.term_id
                     WHERE r2.major_id = r.major_id
                       AND r2.class_id = r.class_id
                       AND t2.start <= s.enrollment)
),
summary AS (
    SELECT student_id, student_name, major, enrollment,
           DATE_ADD(enrollment, INTERVAL 2 YEAR) AS waiver_expires,
           SUM(CASE WHEN req_status <> 'MET' THEN 1 ELSE 0 END) AS areas_not_met,
           GROUP_CONCAT(CASE WHEN req_status <> 'MET' THEN subject END) AS open_areas
    FROM compliance
    GROUP BY student_id, student_name, major, enrollment
)
SELECT student_id, student_name, major, enrollment, waiver_expires, areas_not_met, open_areas,
       CASE WHEN waiver_expires < '2025-12-12' THEN 'PAST DEADLINE' ELSE 'IN WINDOW' END AS deadline_status
FROM summary
WHERE areas_not_met > 0
ORDER BY waiver_expires, student_id;

-- SQ2. Early warning: waivers expiring within 6 months
-- Question: Which non-compliant students have a waiver expiring in the next six months, and which areas are still open?
-- Role: Academic advisor.
-- Supports: deciding whom to contact now.
WITH compliance AS (
    -- one row per student per requirement that applies to them
    SELECT s.id AS student_id, s.name AS student_name, s.enrollment, mj.major,
           c.subject, c.course, r.grade AS required_grade, b.best_grade,
           CASE WHEN b.best_grade IS NULL THEN 'NO GRADE YET'
                WHEN b.best_grade >= r.grade THEN 'MET'
                ELSE 'NOT MET' END AS req_status
    FROM student s
    JOIN major mj       ON mj.id = s.major_id
    JOIN requirements r ON r.major_id = s.major_id
    JOIN term t         ON t.id = r.term_id
    JOIN class c        ON c.id = r.class_id
    LEFT JOIN (SELECT student_id, class_id, MAX(grade) AS best_grade
               FROM class_history
               GROUP BY student_id, class_id) b
           ON b.student_id = s.id AND b.class_id = r.class_id
    -- requirement version in force on the student's enrollment date
    WHERE t.start = (SELECT MAX(t2.start)
                     FROM requirements r2
                     JOIN term t2 ON t2.id = r2.term_id
                     WHERE r2.major_id = r.major_id
                       AND r2.class_id = r.class_id
                       AND t2.start <= s.enrollment)
),
summary AS (
    SELECT student_id, student_name, major, enrollment,
           DATE_ADD(enrollment, INTERVAL 2 YEAR) AS waiver_expires,
           SUM(CASE WHEN req_status <> 'MET' THEN 1 ELSE 0 END) AS areas_not_met,
           GROUP_CONCAT(CASE WHEN req_status <> 'MET' THEN subject END) AS open_areas
    FROM compliance
    GROUP BY student_id, student_name, major, enrollment
)
SELECT student_id, student_name, major, waiver_expires, areas_not_met, open_areas
FROM summary
WHERE areas_not_met > 0
  AND waiver_expires >= '2025-12-12'
  AND waiver_expires <  DATE_ADD('2025-12-12', INTERVAL 6 MONTH)
ORDER BY waiver_expires, student_id;

-- SQ3. Students who should have a hold but do not
-- Question: Which non-compliant students are past their two-year deadline and have no active hold?
-- Role: TSI coordinator (Ms. Harris), who places holds manually.
-- Supports: catching students who slipped through, since the hold is placed by hand and nothing automatically checks it.
WITH compliance AS (
    -- one row per student per requirement that applies to them
    SELECT s.id AS student_id, s.name AS student_name, s.enrollment, mj.major,
           c.subject, c.course, r.grade AS required_grade, b.best_grade,
           CASE WHEN b.best_grade IS NULL THEN 'NO GRADE YET'
                WHEN b.best_grade >= r.grade THEN 'MET'
                ELSE 'NOT MET' END AS req_status
    FROM student s
    JOIN major mj       ON mj.id = s.major_id
    JOIN requirements r ON r.major_id = s.major_id
    JOIN term t         ON t.id = r.term_id
    JOIN class c        ON c.id = r.class_id
    LEFT JOIN (SELECT student_id, class_id, MAX(grade) AS best_grade
               FROM class_history
               GROUP BY student_id, class_id) b
           ON b.student_id = s.id AND b.class_id = r.class_id
    -- requirement version in force on the student's enrollment date
    WHERE t.start = (SELECT MAX(t2.start)
                     FROM requirements r2
                     JOIN term t2 ON t2.id = r2.term_id
                     WHERE r2.major_id = r.major_id
                       AND r2.class_id = r.class_id
                       AND t2.start <= s.enrollment)
),
summary AS (
    SELECT student_id, student_name, major, enrollment,
           DATE_ADD(enrollment, INTERVAL 2 YEAR) AS waiver_expires,
           SUM(CASE WHEN req_status <> 'MET' THEN 1 ELSE 0 END) AS areas_not_met,
           GROUP_CONCAT(CASE WHEN req_status <> 'MET' THEN subject END) AS open_areas
    FROM compliance
    GROUP BY student_id, student_name, major, enrollment
)
SELECT sm.student_id, sm.student_name, sm.major, sm.waiver_expires, sm.areas_not_met, sm.open_areas
FROM summary sm
WHERE sm.areas_not_met > 0
  AND sm.waiver_expires < '2025-12-12'
  AND NOT EXISTS (SELECT 1
                  FROM hold h
                  WHERE h.student_id = sm.student_id
                    AND h.is_active = 1)
ORDER BY sm.student_id;

-- SQ4. Hold status feed for the Howdy TSI screen
-- Question: For every student, do they have an active hold and, if so, when was it placed and why?
-- Role: Registrar / student services staff who maintain the TSI status screen.
-- Supports: the screen that needs to know whether a student has a hold on their account and its date.
SELECT s.id, s.name, u.email,
       CASE WHEN h.id IS NULL THEN 'No active hold' ELSE 'ACTIVE HOLD' END AS hold_status,
       h.placement_date, h.reason
FROM student s
JOIN `user` u ON s.user_id = u.id
LEFT JOIN hold h ON h.student_id = s.id AND h.is_active = 1
ORDER BY (h.id IS NULL), h.placement_date, s.id;

-- SQ5. Advisor caseload and reporting line
-- Question: How many students and notes does each advisor have, when was their last note, and who do they report to?
-- Role: Advising manager / supervisor.
-- Supports: balancing caseloads and spotting advisors who have not documented recent contact.
SELECT a.id, a.name AS advisor, sup.name AS supervisor,
       COUNT(DISTINCT n.student_id) AS students_with_notes,
       COUNT(n.id) AS total_notes,
       MAX(n.creation_time) AS last_note
FROM advisor a
LEFT JOIN advisor sup ON a.supervisor_id = sup.id
LEFT JOIN advising_notes n ON n.advisor_id = a.id
GROUP BY a.id, a.name, sup.name
ORDER BY a.id;

-- SQ6. How long holds take to resolve
-- Question: For holds that have been lifted, how many days did each take and which advisor placed it?
-- Role: TSI coordinator / advising manager.
-- Supports: spotting slow resolutions.
SELECT h.id AS hold_id, s.name AS student, a.name AS advisor,
       h.placement_date, h.resolved_date,
       DATEDIFF(h.resolved_date, h.placement_date) AS days_to_resolve
FROM hold h
JOIN student s ON h.student_id = s.id
JOIN advisor a ON h.advisor_id = a.id
WHERE h.is_active = 0 AND h.resolved_date IS NOT NULL
ORDER BY days_to_resolve DESC;

