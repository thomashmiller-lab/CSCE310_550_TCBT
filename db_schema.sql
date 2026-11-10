CREATE TABLE `user` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `email` varchar(100) UNIQUE NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` varchar(8) NOT NULL
);

CREATE TABLE `student` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `user_id` integer UNIQUE NOT NULL,
  `name` varchar(50) NOT NULL,
  `major_id` integer NOT NULL,
  `enrollment` date NOT NULL
);

CREATE TABLE `advisor` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `user_id` integer UNIQUE NOT NULL,
  `name` varchar(50) NOT NULL,
  `supervisor_id` integer
);

CREATE TABLE `requirements` (
  `major_id` integer NOT NULL,
  `class_id` integer NOT NULL,
  `term_id` integer NOT NULL,
  `grade` decimal(5,2) NOT NULL,
  PRIMARY KEY (major_id,class_id,term_id),
  CONSTRAINT chk_requirements_grade CHECK (`grade` BETWEEN 0 AND 100)
);

CREATE TABLE `term` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `semester` varchar(15),
  `start` date NOT NULL,
  `end` date NOT NULL
);

CREATE TABLE `major` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `major` varchar(50) NOT NULL,
  `department` varchar(50)
);

CREATE TABLE `class` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `course` varchar(25) NOT NULL,
  `name` varchar(50) NOT NULL,
  `subject` ENUM ('Math', 'Reading', 'Writing') NOT NULL
);

CREATE TABLE `advising_notes` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `student_id` integer NOT NULL,
  `advisor_id` integer NOT NULL,
  `note_text` varchar(500) NOT NULL,
  `creation_time` datetime
);

CREATE TABLE `major_history` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `student_id` integer NOT NULL,
  `old_major` integer NOT NULL,
  `start` datetime NOT NULL,
  `end` datetime
);

CREATE TABLE `class_history` (
  `student_id` integer NOT NULL,
  `class_id` integer NOT NULL,
  `attempt_number` integer NOT NULL,
  `grade` decimal(5,2),
  PRIMARY KEY (student_id,class_id,attempt_number),
  CONSTRAINT chk_class_history_grade CHECK (`grade` BETWEEN 0 AND 100)
);

CREATE TABLE `hold` (
  `id` integer PRIMARY KEY AUTO_INCREMENT,
  `student_id` integer NOT NULL,
  `advisor_id` integer NOT NULL,
  `reason` varchar(255) NOT NULL,
  `placement_date` date NOT NULL,
  `resolved_date` date,
  `is_active` bool NOT NULL DEFAULT true
);


ALTER TABLE `student` ADD FOREIGN KEY (`user_id`) REFERENCES `user` (`id`);
ALTER TABLE `student` ADD FOREIGN KEY (`major_id`) REFERENCES `major` (`id`);
ALTER TABLE `advisor` ADD FOREIGN KEY (`user_id`) REFERENCES `user` (`id`);
ALTER TABLE `advisor` ADD FOREIGN KEY (`supervisor_id`) REFERENCES `advisor` (`id`);
ALTER TABLE `requirements` ADD FOREIGN KEY (`major_id`) REFERENCES `major` (`id`);
ALTER TABLE `requirements` ADD FOREIGN KEY (`class_id`) REFERENCES `class` (`id`);
ALTER TABLE `requirements` ADD FOREIGN KEY (`term_id`) REFERENCES `term` (`id`);
ALTER TABLE `advising_notes` ADD FOREIGN KEY (`student_id`) REFERENCES `student` (`id`);
ALTER TABLE `advising_notes` ADD FOREIGN KEY (`advisor_id`) REFERENCES `advisor` (`id`);
ALTER TABLE `major_history` ADD FOREIGN KEY (`student_id`) REFERENCES `student` (`id`);
ALTER TABLE `major_history` ADD FOREIGN KEY (`old_major`) REFERENCES `major` (`id`);
ALTER TABLE `class_history` ADD FOREIGN KEY (`student_id`) REFERENCES `student` (`id`);
ALTER TABLE `class_history` ADD FOREIGN KEY (`class_id`) REFERENCES `class` (`id`);
ALTER TABLE `hold` ADD FOREIGN KEY (`student_id`) REFERENCES `student` (`id`);
ALTER TABLE `hold` ADD FOREIGN KEY (`advisor_id`) REFERENCES `advisor` (`id`);