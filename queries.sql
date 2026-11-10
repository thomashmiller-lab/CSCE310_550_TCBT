-- 1. Multi-table join
-- Business question: Which advising notes were written most recently, by which advisor, about which student, and what major is that student in?
SELECT n.id AS note_id,
       st.name AS student,
       mj.major,
       adv.name AS advisor,
       n.creation_time,
       SUBSTR(n.note_text, 1, 50) AS note_preview
FROM advising_notes n
JOIN student st ON n.student_id = st.id
JOIN major   mj ON st.major_id  = mj.id
JOIN advisor adv ON n.advisor_id = adv.id
ORDER BY n.creation_time DESC
LIMIT 10;

-- 2. Outer join
-- Business question: Which students have no recorded course attempts at all?
SELECT s.id, s.name, mj.major, s.enrollment
FROM student s
JOIN major mj ON s.major_id = mj.id
LEFT JOIN class_history ch ON ch.student_id = s.id
WHERE ch.student_id IS NULL
ORDER BY s.id;

-- 3. Subquery
-- Business question: Which students currently have an active hold on their account, and in what major?
SELECT s.id, s.name, mj.major
FROM student s
JOIN major mj ON s.major_id = mj.id
WHERE s.id IN (SELECT h.student_id
               FROM hold h
               WHERE h.is_active = 1)
ORDER BY s.id;

-- 4. Correlated subquery
-- Business question: What mastery grade does each major require for each class as of Spring 2025 (term 8)?
SELECT m.major, c.course, r.grade AS required_grade, t.semester AS in_effect_since
FROM requirements r
JOIN term  t ON r.term_id  = t.id
JOIN major m ON r.major_id = m.id
JOIN class c ON r.class_id = c.id
WHERE t.start = (SELECT MAX(t2.start)
                 FROM requirements r2
                 JOIN term t2 ON r2.term_id = t2.id
                 WHERE r2.major_id = r.major_id
                   AND r2.class_id = r.class_id
                   AND t2.start <= (SELECT start FROM term WHERE id = 8))
ORDER BY m.id, c.id;

-- 5. Aggregation with GROUP BY and HAVING
-- Business question: Which students have retaken the same course, how many attempts did they use, and what was their best grade?
SELECT s.name AS student, c.course, COUNT(*) AS attempts, MAX(ch.grade) AS best_grade
FROM class_history ch
JOIN student s ON ch.student_id = s.id
JOIN class   c ON ch.class_id   = c.id
GROUP BY s.id, s.name, c.id, c.course
HAVING COUNT(*) > 1
ORDER BY s.id;

