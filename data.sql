INSERT INTO `user` (`id`, `email`, `password_hash`, `role`) VALUES
(1,  'jarma.h@tamu.edu',      'hash_8f2a1c', 'student'),
(2,  'derp.w@tamu.edu',       'hash_3d9e71', 'student'),
(3,  'maria.lopez@tamu.edu',  'hash_a1b2c3', 'student'),
(4,  'kevin.tran@tamu.edu',   'hash_bb44aa', 'student'),
(5,  'sofia.nguyen@tamu.edu', 'hash_cc88dd', 'student'),
(6,  'ethan.brooks@tamu.edu', 'hash_ee11ff', 'student'),
(7,  'ava.patel@tamu.edu',    'hash_112233', 'student'),
(8,  'noah.kim@tamu.edu',     'hash_445566', 'student'),
(9,  'liam.garcia@tamu.edu',  'hash_778899', 'student'),
(10, 'mia.chen@tamu.edu',     'hash_99aabb', 'student'),
(11, 'oliver.diaz@tamu.edu',  'hash_ccddee', 'student'),
(12, 'emma.rogers@tamu.edu',  'hash_ffeedd', 'student'),
(13, 'lucas.santos@tamu.edu', 'hash_123abc', 'student'),
(14, 'zoe.walker@tamu.edu',   'hash_456def', 'student'),
(15, 'mason.reid@tamu.edu',   'hash_789ghi', 'student'),
(16, 'chloe.adams@tamu.edu',  'hash_abc123', 'student'),
(17, 'jacob.fields@tamu.edu', 'hash_def456', 'student'),
(18, 'lily.nelson@tamu.edu',  'hash_ghi789', 'student'),
(19, 'dylan.ortiz@tamu.edu',  'hash_jkl012', 'student'),
(20, 'grace.hall@tamu.edu',   'hash_mno345', 'student'),
(21, 'shawna.miller@tamu.edu','hash_s1h2a3', 'advisor'),
(22, 'thomas.reeves@tamu.edu','hash_t4h5o6', 'advisor'),
(23, 'priya.subram@tamu.edu', 'hash_p7r8i9', 'advisor'),
(24, 'carlos.mendez@tamu.edu','hash_c1m2e3', 'advisor'),
(25, 'natalie.ford@tamu.edu', 'hash_n4f5o6', 'advisor');

INSERT INTO `major` (`id`, `major`, `department`) VALUES
(1, 'Computer Science',        'Engineering'),
(2, 'Business',                'Business'),
(3, 'Cybersecurity',           'Engineering'),
(4, 'Mathematics',             'Science'),
(5, 'English',                 'Liberal Arts'),
(6, 'Biology',                 'Science'),
(7, 'Marine Biology',          'Science'),
(8, 'Maritime Administration', 'Business');

INSERT INTO `class` (`id`, `course`, `name`, `subject`) VALUES
(1,  'MATH 142', 'Business Mathematics I',             'Math'),
(2,  'MATH 147', 'Elementary Functions I',             'Math'),
(3,  'MATH 151', 'Engineering Mathematics I',          'Math'),
(4,  'MATH 166', 'Topics in Contemporary Mathematics', 'Math'),
(5,  'HIST 105', 'History of the United States',       'Reading'),
(6,  'POLS 206', 'American National Government',       'Reading'),
(7,  'PHIL 240', 'Introduction to Philosophy',         'Reading'),
(8,  'COMM 203', 'Public Speaking',                    'Reading'),
(9,  'ENGL 104', 'Composition and Rhetoric I',         'Writing'),
(10, 'ENGL 210', 'Technical and Business Writing',     'Writing'),
(11, 'ENGL 301', 'Advanced Composition',               'Writing'),
(12, 'ENGL 302', 'Business Writing',                   'Writing');

INSERT INTO `term` (`id`, `semester`, `start`, `end`) VALUES
(1, 'Fall 2022',   '2022-08-29', '2022-12-16'),
(2, 'Spring 2023', '2023-01-17', '2023-05-12'),
(3, 'Summer 2023', '2023-06-05', '2023-08-04'),
(4, 'Fall 2023',   '2023-08-28', '2023-12-15'),
(5, 'Spring 2024', '2024-01-16', '2024-05-10'),
(6, 'Summer 2024', '2024-06-03', '2024-08-02'),
(7, 'Fall 2024',   '2024-08-26', '2024-12-13'),
(8, 'Spring 2025', '2025-01-21', '2025-05-09'),
(9, 'Fall 2025',   '2025-08-25', '2025-12-12');

INSERT INTO `student` (`id`, `user_id`, `name`, `major_id`, `enrollment`) VALUES
(1,  1,  'Jarma H.',      1, '2023-08-28'),
(2,  2,  'Derp W.',       2, '2022-08-29'),
(3,  3,  'Maria Lopez',   3, '2023-08-28'),
(4,  4,  'Kevin Tran',    4, '2022-08-29'),
(5,  5,  'Sofia Nguyen',  5, '2024-08-26'),
(6,  6,  'Ethan Brooks',  6, '2023-01-17'),
(7,  7,  'Ava Patel',     7, '2024-01-16'),
(8,  8,  'Noah Kim',      8, '2022-08-29'),
(9,  9,  'Liam Garcia',   1, '2024-08-26'),
(10, 10, 'Mia Chen',      2, '2023-08-28'),
(11, 11, 'Oliver Diaz',   3, '2024-01-16'),
(12, 12, 'Emma Rogers',   4, '2022-08-29'),
(13, 13, 'Lucas Santos',  5, '2024-08-26'),
(14, 14, 'Zoe Walker',    6, '2023-08-28'),
(15, 15, 'Mason Reid',    7, '2024-01-16'),
(16, 16, 'Chloe Adams',   8, '2022-08-29'),
(17, 17, 'Jacob Fields',  1, '2025-08-25'),
(18, 18, 'Lily Nelson',   2, '2024-08-26'),
(19, 19, 'Dylan Ortiz',   3, '2025-08-25'),
(20, 20, 'Grace Hall',    4, '2023-01-17');

INSERT INTO `advisor` (`id`, `user_id`, `name`, `supervisor_id`) VALUES
(1, 21, 'Shawna Miller',      NULL),
(2, 22, 'Thomas Reeves',      1),
(3, 23, 'Priya Subramaniam',  1),
(4, 24, 'Carlos Mendez',      2),
(5, 25, 'Natalie Ford',       2);

-- PK: major_id, class_id, term_id)
-- grade = minimum TCB mastery grade, NOT a student's grade.
-- Effective-dated: a row is inserted only when a threshold is first set or changes. 
-- Requirement in force for term X = row with the latest term.start <= term X's start.
INSERT INTO `requirements` (`major_id`, `class_id`, `term_id`, `grade`) VALUES
-- Major 1: Computer Science
(1, 3,  1, 90.00),   -- MATH 151 (baseline)
(1, 3,  7, 92.00),   -- MATH 151 (tightened Fall 2024)
(1, 7,  1, 80.00),
(1, 9,  1, 80.00),
-- Major 2: Business
(2, 1,  1, 75.00),   -- MATH 142 (baseline)
(2, 1,  8, 78.00),   -- MATH 142 (tightened Spring 2025)
(2, 6,  1, 75.00),
(2, 12, 1, 75.00),
-- Major 3: Cybersecurity
(3, 3,  1, 88.00),
(3, 7,  1, 78.00),
(3, 9,  1, 78.00),
-- Major 4: Mathematics
(4, 4,  1, 92.00),
(4, 8,  1, 70.00),
(4, 11, 1, 70.00),
-- Major 5: English
(5, 1,  1, 70.00),
(5, 7,  1, 85.00),
(5, 9,  1, 85.00),
-- Major 6: Biology
(6, 2,  1, 80.00),
(6, 5,  1, 75.00),
(6, 9,  1, 75.00),
-- Major 7: Marine Biology
(7, 2,  1, 80.00),
(7, 5,  1, 75.00),
(7, 9,  1, 75.00),
-- Major 8: Maritime Administration
(8, 1,  1, 72.00),
(8, 6,  1, 72.00),
(8, 10, 1, 72.00);

-- Student 20 intentionally has none.
INSERT INTO `advising_notes` (`id`, `student_id`, `advisor_id`, `note_text`, `creation_time`) VALUES
(1,  2,  1, 'Intake meeting. Business major with TSI waiver; documents verified through Greenlight Locker and TSDS number on file. Waiver window is two years from admission. Advised starting math coursework in the first year.', '2022-09-12 09:30:00'),
(2,  4,  1, 'Intake meeting. Mathematics major, waiver verified. Reviewed that math, reading, and writing are tracked separately and all three must be compliant within two years.', '2022-09-14 10:15:00'),
(3,  8,  1, 'Intake meeting. Maritime Administration major, waiver verified via Greenlight. No bridge-related courses attempted yet. Recommended MATH 142 and POLS 206 next term.', '2022-09-15 13:00:00'),
(4,  12, 1, 'Intake meeting. Mathematics major, waiver paperwork received and verified. Discussed the two-year deadline and the hold that is placed if requirements are not met.', '2022-09-20 11:45:00'),
(5,  16, 1, 'Intake meeting. Maritime Administration major. Student unsure which content areas the waiver covers; will confirm against the Greenlight record and follow up.', '2022-09-21 14:20:00'),
(6,  6,  2, 'Intake meeting. Biology major, waiver verified. Plans to take MATH 147 in the spring to start on the math requirement.', '2023-01-31 10:00:00'),
(7,  2,  1, 'End-of-spring grade check. No qualifying courses attempted in any content area yet. Warned student that the two-year window is about halfway over.', '2023-05-16 10:00:00'),
(8,  1,  2, 'Intake meeting. Computer Science major, waiver verified. Needs a 90 in MATH 151 to meet the CS mastery requirement; plans to take it in the first year.', '2023-09-11 09:00:00'),
(9,  3,  2, 'Intake meeting. Enrolled as a Computer Science major, waiver verified. Student mentioned interest in security and may switch majors.', '2023-09-12 13:30:00'),
(10, 10, 2, 'Intake meeting. Enrolled as an English major, waiver on file. Considering a switch to Business. Math is the weakest area; recommended starting MATH 142 early.', '2023-09-13 11:00:00'),
(11, 14, 2, 'Intake meeting. Biology major, waiver verified. Planning HIST 105 and ENGL 104 during the first year.', '2023-09-14 15:00:00'),
(12, 7,  4, 'Intake meeting. Marine Biology major, waiver verified through Greenlight. Discussed starting with MATH 147 this spring.', '2024-01-30 10:30:00'),
(13, 11, 4, 'Intake meeting. Cybersecurity major, waiver verified. Math is the priority; MATH 151 threshold is 88 for this major.', '2024-02-01 14:00:00'),
(14, 15, 4, 'Intake meeting. Marine Biology major. Waiver submitted late; verification pending on the Greenlight record.', '2024-02-02 09:45:00'),
(15, 5,  3, 'Intake meeting. English major, waiver verified. Writing threshold is high for this major, so recommended ENGL 104 in the first semester.', '2024-09-10 10:00:00'),
(16, 9,  3, 'Intake meeting. Computer Science major, waiver verified. Student is reconsidering major; will revisit after the first semester of grades.', '2024-09-11 11:15:00'),
(17, 13, 3, 'Intake meeting. Student transferred in from Business to English. Confirmed the requirements for the new major apply. Waiver verified.', '2024-09-12 13:00:00'),
(18, 18, 3, 'Intake meeting. Business major, waiver verified. Plans MATH 142 and ENGL 302 this year.', '2024-09-13 15:30:00'),
(19, 17, 5, 'Intake meeting. Computer Science major, new waiver verified. Two-year window runs through Fall 2027. Encouraged taking MATH 151 early.', '2025-09-08 10:00:00'),
(20, 19, 5, 'Intake meeting. Cybersecurity major, waiver verified. Reviewed content-area requirements and the hold policy.', '2025-09-09 11:30:00');

INSERT INTO `major_history` (`id`, `student_id`, `old_major`, `start`, `end`) VALUES
(1, 20, 6, '2023-01-17 00:00:00', '2023-08-28 00:00:00'),  -- Biology -> Mathematics
(2, 10, 5, '2023-08-28 00:00:00', '2023-12-15 00:00:00'),  -- English -> Business
(3, 3,  1, '2023-08-28 00:00:00', '2024-05-10 00:00:00'),  -- Computer Science -> Cybersecurity
(4, 13, 2, '2024-08-26 00:00:00', '2024-09-06 00:00:00'),  -- Business -> English
(5, 9,  1, '2024-08-26 00:00:00', '2025-01-21 00:00:00'),  -- Computer Science -> Cybersecurity
(6, 9,  3, '2025-01-21 00:00:00', '2025-05-09 00:00:00');  -- Cybersecurity -> back to Computer Science


-- Students 2 and 19 intentionally have no rows.
INSERT INTO `class_history` (`student_id`, `class_id`, `attempt_number`, `grade`) VALUES
-- Compliant students: 1, 3, 6, 10, 12, 20
(1,  3,  1, 87.00),
(1,  3,  2, 93.50),
(1,  7,  1, 85.00),
(1,  9,  1, 88.25),
(3,  3,  1, 91.00),
(3,  7,  1, 82.50),
(3,  9,  1, 80.00),
(6,  2,  1, 84.00),
(6,  5,  1, 79.50),
(6,  9,  1, 88.00),
(10, 1,  1, 81.00),
(10, 6,  1, 77.00),
(10, 12, 1, 82.50),
(12, 4,  1, 80.00),
(12, 4,  2, 93.00),
(12, 8,  1, 72.00),
(12, 11, 1, 71.00),
(20, 4,  1, 94.00),
(20, 8,  1, 85.00),
(20, 11, 1, 78.00),
-- Fall 2022 cohort, not compliant: 4, 8, 16 (student 2 has no rows)
(4,  4,  1, 85.00),
(4,  4,  2, 89.50),
(4,  8,  1, 74.00),
(8,  1,  1, 58.00),
(16, 1,  1, 70.00),
(16, 6,  1, 76.00),
-- In progress: 5, 7, 9, 11, 13, 14, 15, 18
(5,  1,  1, 72.00),
(5,  7,  1, 88.00),
(5,  9,  1, 82.00),
(7,  2,  1, 81.00),
(7,  5,  1, 79.00),
(9,  3,  1, 88.00),
(9,  7,  1, 84.00),
(11, 3,  1, 79.00),
(11, 3,  2, 90.00),
(11, 7,  1, 85.00),
(13, 1,  1, 75.00),
(13, 7,  1, 83.00),
(14, 2,  1, 86.00),
(14, 5,  1, 90.00),
(15, 2,  1, 72.00),
(15, 5,  1, 80.00),
(18, 1,  1, 80.00),
(18, 6,  1, 78.00),
-- Just started (Fall 2025)
(17, 3,  1, NULL);

-- Active: 2, 4, 8, 16 (two-year deadline passed, Aug 2024).
-- Resolved (is_active = 0): 12 (compliant after retake),
-- 15 (late waiver verified), 13 (transfer credit review done).
INSERT INTO `hold` (`id`, `student_id`, `advisor_id`, `reason`, `placement_date`, `resolved_date`, `is_active`) VALUES
(1, 15, 4, 'Waiver verification pending: Greenlight Locker record not yet confirmed.', '2024-02-05', '2024-03-12', 0),
(2, 2,  1, 'Two-year TSI waiver window ended without compliance in any content area. No math, reading, or writing course completed.', '2024-08-30', NULL, 1),
(3, 4,  1, 'Two-year TSI waiver window ended. Math below the 92 mastery threshold after retake; writing not attempted.', '2024-08-30', NULL, 1),
(4, 8,  1, 'Two-year TSI waiver window ended. MATH 142 grade below the 72 threshold; reading and writing not attempted.', '2024-08-30', NULL, 1),
(5, 12, 1, 'Two-year TSI waiver window ended before math mastery was met. Lifted after MATH 166 retake met the 92 threshold.', '2024-08-30', '2025-01-24', 0),
(6, 16, 1, 'Two-year TSI waiver window ended. MATH 142 grade below the 72 threshold; writing not attempted.', '2024-08-30', NULL, 1),
(7, 13, 3, 'Transfer credit review: prior coursework had to be checked against requirements for the new major. Completed.', '2024-09-12', '2024-10-03', 0);
