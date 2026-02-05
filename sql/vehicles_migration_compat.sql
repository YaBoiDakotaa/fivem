-- Compatibility migration: add columns only if missing (works on older MySQL/MariaDB)
-- Run with: mysql -u <user> -p <database> < vehicles_migration_compat.sql

SET @tbl = 'player_vehicles';

-- impounded
SELECT COUNT(*) INTO @cnt FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @tbl AND COLUMN_NAME = 'impounded';
SET @sql = IF(@cnt=0,
  'ALTER TABLE `player_vehicles` ADD `impounded` TINYINT(1) NOT NULL DEFAULT 0',
  'SELECT "impounded_exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- impound_reason
SELECT COUNT(*) INTO @cnt FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @tbl AND COLUMN_NAME = 'impound_reason';
SET @sql = IF(@cnt=0,
  'ALTER TABLE `player_vehicles` ADD `impound_reason` VARCHAR(255) DEFAULT NULL',
  'SELECT "impound_reason_exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- last_location
SELECT COUNT(*) INTO @cnt FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @tbl AND COLUMN_NAME = 'last_location';
SET @sql = IF(@cnt=0,
  'ALTER TABLE `player_vehicles` ADD `last_location` VARCHAR(255) DEFAULT NULL',
  'SELECT "last_location_exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- health
SELECT COUNT(*) INTO @cnt FROM INFORMATION_SCHEMA.COLUMNS
 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = @tbl AND COLUMN_NAME = 'health';
SET @sql = IF(@cnt=0,
  'ALTER TABLE `player_vehicles` ADD `health` INT(11) DEFAULT NULL',
  'SELECT "health_exists"');
PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Quick verification queries (run after the migration completes):
-- DESCRIBE player_vehicles;
-- SELECT COLUMN_NAME,COLUMN_TYPE,IS_NULLABLE,COLUMN_DEFAULT FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='player_vehicles' AND COLUMN_NAME IN ('impounded','impound_reason','last_location','health');
-- SELECT COUNT(*) AS total_rows, SUM(COALESCE(impounded,0)) AS impounded_count FROM player_vehicles;
-- SELECT id,plate,impounded,impound_reason FROM player_vehicles WHERE impounded<>0 OR impound_reason IS NOT NULL LIMIT 25;
