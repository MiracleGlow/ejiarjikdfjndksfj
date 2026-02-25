-- ============================================================
-- MIGRATION: Rombak Total Sistem Kalender
-- Run this against the 'ozify' database
-- ============================================================

-- 1. Add new columns to calendar_events
ALTER TABLE `calendar_events`
  ADD COLUMN `event_date` DATE NULL AFTER `team_id`,
  ADD COLUMN `recurrence_type` ENUM('none','daily','weekly','monthly') NOT NULL DEFAULT 'none' AFTER `event_date`,
  ADD COLUMN `recurrence_parent_id` INT NULL AFTER `recurrence_type`,
  ADD COLUMN `recurrence_day` INT NULL AFTER `recurrence_parent_id`,
  ADD COLUMN `recurrence_end_generated` DATE NULL AFTER `recurrence_day`,
  ADD COLUMN `reminder_minutes` INT NULL AFTER `recurrence_end_generated`,
  ADD COLUMN `is_exception` TINYINT(1) NOT NULL DEFAULT 0 AFTER `reminder_minutes`;

-- 2. Populate event_date from start_time for existing data
UPDATE `calendar_events` SET `event_date` = DATE(`start_time`) WHERE `event_date` IS NULL;

-- 3. Make event_date NOT NULL after populating
ALTER TABLE `calendar_events` MODIFY COLUMN `event_date` DATE NOT NULL;

-- 4. Make start_time and end_time nullable (Event stamps don't need time)
ALTER TABLE `calendar_events` MODIFY COLUMN `start_time` DATETIME NULL;
ALTER TABLE `calendar_events` MODIFY COLUMN `end_time` DATETIME NULL;

-- 5. Change type enum: harian -> kegiatan (add 'kegiatan' first, migrate data, then remove 'harian')
ALTER TABLE `calendar_events` MODIFY COLUMN `type` ENUM('harian','divisi','event','kegiatan') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL;
UPDATE `calendar_events` SET `type` = 'kegiatan' WHERE `type` = 'harian';
ALTER TABLE `calendar_events` MODIFY COLUMN `type` ENUM('kegiatan','divisi','event') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL;

-- 6. Add FK for recurrence_parent_id (self-reference)
ALTER TABLE `calendar_events`
  ADD KEY `fk_recurrence_parent` (`recurrence_parent_id`),
  ADD CONSTRAINT `fk_recurrence_parent` FOREIGN KEY (`recurrence_parent_id`) REFERENCES `calendar_events` (`id`) ON DELETE CASCADE;

-- 7. Add index for event_date for fast calendar queries
ALTER TABLE `calendar_events` ADD INDEX `idx_event_date` (`event_date`);

-- 8. Create calendar_event_participants table
CREATE TABLE `calendar_event_participants` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `event_id` INT NOT NULL,
  `user_id` INT NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_event_participant` (`event_id`, `user_id`),
  KEY `fk_participant_event` (`event_id`),
  KEY `fk_participant_user` (`user_id`),
  CONSTRAINT `fk_participant_event` FOREIGN KEY (`event_id`) REFERENCES `calendar_events` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_participant_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 9. Create calendar_reminders_sent table (deduplication for reminder notifications)
CREATE TABLE `calendar_reminders_sent` (
  `id` INT NOT NULL AUTO_INCREMENT,
  `event_id` INT NOT NULL,
  `user_id` INT NOT NULL,
  `sent_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_reminder_sent` (`event_id`, `user_id`),
  KEY `fk_reminder_event` (`event_id`),
  KEY `fk_reminder_user` (`user_id`),
  CONSTRAINT `fk_reminder_event` FOREIGN KEY (`event_id`) REFERENCES `calendar_events` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reminder_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- 10. Set default values for existing records
UPDATE `calendar_events` SET `recurrence_type` = 'none', `is_exception` = 0 WHERE `recurrence_parent_id` IS NULL;

-- Done!
