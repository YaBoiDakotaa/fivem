-- player_vehicles table for qbx_garage
CREATE TABLE IF NOT EXISTS `player_vehicles` (
	`id` int(11) NOT NULL AUTO_INCREMENT,
	`citizenid` varchar(50) NOT NULL,
	`plate` varchar(20) NOT NULL,
	`vehicle` longtext DEFAULT NULL,
	`state` varchar(20) NOT NULL DEFAULT 'stored',
	`garage` varchar(50) DEFAULT NULL,
	`impounded` tinyint(1) NOT NULL DEFAULT 0,
	`impound_reason` varchar(255) DEFAULT NULL,
	`last_location` varchar(255) DEFAULT NULL,
	`health` int(11) DEFAULT NULL,
	`mods` longtext DEFAULT NULL,
	`created_at` datetime DEFAULT CURRENT_TIMESTAMP,
	PRIMARY KEY (`id`),
	KEY `idx_citizen` (`citizenid`),
	UNIQUE KEY `unique_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
