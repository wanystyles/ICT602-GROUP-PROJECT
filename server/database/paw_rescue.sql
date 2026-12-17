-- ============================================================================
-- Paw Rescue: Crowdsourced Stray Animal Reporting & Rescue Monitoring System
-- ICT602 Mobile Technology - MySQL Database Schema & Seed Data
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `paw_rescue`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `paw_rescue`;

-- ----------------------------------------------------------------------------
-- 1. Users Table (Mobile App Users + Web Admin Accounts)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `users` (
  `user_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(120) NOT NULL,
  `username` VARCHAR(60) NOT NULL,
  `email` VARCHAR(150) NOT NULL DEFAULT '',
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('user', 'admin') NOT NULL DEFAULT 'user',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uk_users_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. Animal Cases Table
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `animal_cases` (
  `case_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NULL,
  `username` VARCHAR(60) NOT NULL,
  `reporter_name` VARCHAR(120) NOT NULL,
  `animal_type` VARCHAR(40) NOT NULL,
  `case_category` VARCHAR(60) NOT NULL,
  `description` TEXT NOT NULL,
  `photo_path` VARCHAR(255) NULL DEFAULT NULL,
  `latitude` DECIMAL(10, 7) NOT NULL,
  `longitude` DECIMAL(10, 7) NOT NULL,
  `status` ENUM('New', 'Rescue in Progress', 'Rescued') NOT NULL DEFAULT 'New',
  `user_agent` VARCHAR(255) NOT NULL DEFAULT 'Unknown',
  `reported_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`case_id`),
  KEY `idx_cases_status` (`status`),
  KEY `idx_cases_animal_type` (`animal_type`),
  KEY `idx_cases_category` (`case_category`),
  KEY `idx_cases_reported_at` (`reported_at`),
  CONSTRAINT `fk_cases_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. Shelters & Rescue Centers Table
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `shelters` (
  `shelter_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(150) NOT NULL,
  `phone` VARCHAR(40) NOT NULL DEFAULT '',
  `address` VARCHAR(255) NOT NULL,
  `operating_hours` VARCHAR(100) NOT NULL DEFAULT '09:00 AM - 06:00 PM',
  `latitude` DECIMAL(10, 7) NULL DEFAULT NULL,
  `longitude` DECIMAL(10, 7) NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`shelter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Seed Default Accounts
-- Mobile users password: password123
-- Admin user password:   admin123
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO `users` (`user_id`, `full_name`, `username`, `email`, `password_hash`, `role`) VALUES
  (1, 'System Administrator', 'admin', 'admin@pawrescue.org', '$2y$10$iP3DB7YGCMkengbsRQM3Kul7Djywq30bq8ea.a9Z0j3b6Cdby/wMu', 'admin'),
  (2, 'Idayati Mazlan', 'idayati', 'idayati.mazlan@pawrescue.org', '$2y$10$51TNSPL11fyDb4IDUyZCIeu4Hp0IPJai/KcQg/GcGsXyDxkXBi7pW', 'user'),
  (3, 'Ahmad Faizal', 'ahmad', 'ahmad.faizal@pawrescue.org', '$2y$10$51TNSPL11fyDb4IDUyZCIeu4Hp0IPJai/KcQg/GcGsXyDxkXBi7pW', 'user');

-- ----------------------------------------------------------------------------
-- Seed Realistic Sample Animal Cases (around Melaka / Jasin 2.3115, 102.3218)
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO `animal_cases`
  (`case_id`, `user_id`, `username`, `reporter_name`, `animal_type`, `case_category`, `description`, `photo_path`, `latitude`, `longitude`, `status`, `user_agent`, `reported_at`)
VALUES
  (101, 2, 'idayati', 'Idayati Mazlan', 'Dog', 'Injured Stray', 'Stray brown dog with an injured front left leg resting near the main market entrance. Needs urgent vet care.', NULL, 2.3115000, 102.3218000, 'Rescue in Progress', 'Android 15 (Flutter)', '2026-12-14 09:30:00'),
  (102, 3, 'ahmad', 'Ahmad Faizal', 'Cat', 'Trapped Animal', 'Small tabby kitten trapped inside a roadside storm drain behind the commercial shoplots.', NULL, 2.3148000, 102.3254000, 'New', 'Android 14 (Flutter)', '2026-12-15 14:15:00'),
  (103, 2, 'idayati', 'Idayati Mazlan', 'Cat', 'Abandoned Pet', 'Cardboard box containing three young domestic kittens left outside the community hall.', NULL, 2.3082000, 102.3189000, 'Rescued', 'Android 15 (Flutter)', '2026-12-12 18:45:00'),
  (104, 3, 'ahmad', 'Ahmad Faizal', 'Bird', 'Wildlife in Distress', 'Injured owl unable to fly near the park walking trail; wing appears bruised.', NULL, 2.3169000, 102.3172000, 'New', 'Chrome Web (Flutter)', '2026-12-15 11:05:00'),
  (105, 2, 'idayati', 'Idayati Mazlan', 'Dog', 'Lost Pet', 'Friendly golden mixed-breed dog wearing a red collar wandering near the campus bus stop.', NULL, 2.3095000, 102.3265000, 'Rescued', 'Android 15 (Flutter)', '2026-12-11 16:20:00');

-- ----------------------------------------------------------------------------
-- Seed Sample Rescue Shelters
-- ----------------------------------------------------------------------------
INSERT IGNORE INTO `shelters` (`shelter_id`, `name`, `phone`, `address`, `operating_hours`, `latitude`, `longitude`) VALUES
  (1, 'Melaka Paws Rescue Shelter', '+60 6-281 4420', 'No. 14, Jalan Merlimau, 77300 Jasin, Melaka', '08:30 AM - 06:30 PM', 2.3125000, 102.3240000),
  (2, 'Hope Animal Clinic & Rehab', '+60 6-232 9910', 'Lot 8, Taman Harmoni, 75450 Ayer Keroh, Melaka', '24 Hours Emergency', 2.2735000, 102.2880000);
