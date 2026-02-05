-- Migration: ensure `player_vehicles` has impounded and impound_reason columns
-- Run with: mysql -u <user> -p <database> < vehicles_migration.sql

ALTER TABLE `player_vehicles`
  ADD COLUMN IF NOT EXISTS `impounded` TINYINT(1) NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS `impound_reason` VARCHAR(255) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `last_location` VARCHAR(255) DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS `health` INT(11) DEFAULT NULL;

-- Quick checks (run after the migration):
SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'player_vehicles';

SELECT COUNT(*) AS total_rows, SUM(CASE WHEN impounded IS NULL THEN 0 ELSE impounded END) AS impounded_count
FROM `player_vehicles`;

SELECT id, citizenid, plate, impounded, impound_reason FROM `player_vehicles` LIMIT 25;
