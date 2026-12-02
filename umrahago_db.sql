-- ========================================================
-- UmrahaGo Production MySQL Database Schema & Dummy Data
-- Database Name: umrahago_db
-- Compatible with XAMPP (Apache + MySQL / phpMyAdmin)
-- ========================================================

CREATE DATABASE IF NOT EXISTS `umrahago_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `umrahago_db`;

-- --------------------------------------------------------
-- 1. Travel Agencies Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `agencies`;
CREATE TABLE `agencies` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `agency_name` VARCHAR(150) NOT NULL,
  `license_number` VARCHAR(100) DEFAULT 'UM-884920',
  `rating` DECIMAL(3,2) DEFAULT 4.90,
  `pilgrims_served` INT(11) DEFAULT 320,
  `active_groups_count` INT(11) DEFAULT 28,
  `mobile` VARCHAR(20) NOT NULL,
  `email` VARCHAR(100) NOT NULL,
  `city` VARCHAR(100) DEFAULT 'Hyderabad',
  `state` VARCHAR(100) DEFAULT 'Telangana',
  `logo_url` TEXT DEFAULT NULL,
  `is_verified` TINYINT(1) DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `agencies` (`id`, `agency_name`, `license_number`, `rating`, `pilgrims_served`, `active_groups_count`, `mobile`, `email`, `city`, `state`, `logo_url`, `is_verified`) VALUES
(1, 'Al-Hidayah Travels & Tours', 'IATA & Ministry Lic: UM-884920', 4.90, 320, 28, '+919876543210', 'alhidayah@umrahago.com', 'Hyderabad', 'Telangana', 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=300', 1),
(2, 'Al-Bait Universal Hajj & Umrah Services', 'Ministry Lic: UM-992104', 4.85, 210, 18, '+919123456789', 'albait@umrahago.com', 'Mumbai', 'Maharashtra', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=300', 1);

-- --------------------------------------------------------
-- 2. Users Table (Pilgrim & Travel Agent Authentication)
-- --------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(150) NOT NULL,
  `agency_name` VARCHAR(150) DEFAULT NULL,
  `mobile_or_email` VARCHAR(150) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `user_role` ENUM('pilgrimUser','travelAgent') NOT NULL DEFAULT 'pilgrimUser',
  `agency_id` INT(11) DEFAULT NULL,
  `status` ENUM('Active','Pending','Blocked') NOT NULL DEFAULT 'Active',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_users_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `users` (`id`, `full_name`, `agency_name`, `mobile_or_email`, `password`, `user_role`, `agency_id`, `status`) VALUES
(1, 'Mohammed Farooq', NULL, '+91 98765 43210', '123456', 'pilgrimUser', NULL, 'Active'),
(2, 'Al-Hidayah Admin', 'Al-Hidayah Travels & Tours', '+91 99765 43210', '123456', 'travelAgent', 1, 'Active'),
(3, 'Pilgrim Demo User', NULL, 'pilgrim@umrahago.com', '123456', 'pilgrimUser', NULL, 'Active'),
(4, 'Agent Demo User', 'Al-Bait Universal Services', 'agent@umrahago.com', '123456', 'travelAgent', 2, 'Active');

-- --------------------------------------------------------
-- 3. Packages Table (Umrah & Ziyarat)
-- --------------------------------------------------------
DROP TABLE IF EXISTS `packages`;
CREATE TABLE `packages` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `agency_id` INT(11) NOT NULL DEFAULT 1,
  `title` VARCHAR(255) NOT NULL,
  `category` ENUM('Economy','Standard','Deluxe','Premium') NOT NULL DEFAULT 'Standard',
  `destination_type` ENUM('Umrah','Baghdad') NOT NULL DEFAULT 'Umrah',
  `badge_text` VARCHAR(50) NOT NULL DEFAULT 'STANDARD',
  `departure_city` VARCHAR(100) NOT NULL,
  `departure_state` VARCHAR(100) NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `available_seats` INT(11) NOT NULL,
  `total_seats` INT(11) NOT NULL,
  `duration_days` INT(11) NOT NULL,
  `validity_expiry_date` DATE NOT NULL,
  `hotel_rating_stars` VARCHAR(50) DEFAULT '4★ Star',
  `makkah_hotel` VARCHAR(150) NOT NULL,
  `makkah_distance` VARCHAR(150) NOT NULL,
  `makkah_nights` VARCHAR(50) NOT NULL,
  `makkah_poster_url` TEXT DEFAULT NULL,
  `madinah_hotel` VARCHAR(150) NOT NULL,
  `madinah_distance` VARCHAR(150) NOT NULL,
  `madinah_nights` VARCHAR(50) NOT NULL,
  `madinah_poster_url` TEXT DEFAULT NULL,
  `najaf_hotel` VARCHAR(150) DEFAULT NULL,
  `najaf_distance` VARCHAR(150) DEFAULT NULL,
  `najaf_nights` VARCHAR(50) DEFAULT NULL,
  `najaf_poster_url` TEXT DEFAULT NULL,
  `transport_type` VARCHAR(100) NOT NULL DEFAULT 'Shared AC Bus',
  `meals_plan` VARCHAR(100) NOT NULL DEFAULT '3 Meals Daily Included',
  `cover_image_url` TEXT NOT NULL,
  `promo_video_url` TEXT DEFAULT NULL,
  `status` ENUM('Active','SoldOut','Inactive') NOT NULL DEFAULT 'Active',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_packages_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `packages` (`id`, `agency_id`, `title`, `category`, `destination_type`, `badge_text`, `departure_city`, `departure_state`, `price`, `available_seats`, `total_seats`, `duration_days`, `validity_expiry_date`, `hotel_rating_stars`, `makkah_hotel`, `makkah_distance`, `makkah_nights`, `makkah_poster_url`, `madinah_hotel`, `madinah_distance`, `madinah_nights`, `madinah_poster_url`, `najaf_hotel`, `najaf_distance`, `najaf_nights`, `najaf_poster_url`, `transport_type`, `meals_plan`, `cover_image_url`, `promo_video_url`, `status`) VALUES
(1, 1, 'Economy Super Saver Package', 'Economy', 'Umrah', 'ECONOMY', 'Mumbai', 'Maharashtra', 44999.00, 12, 30, 7, '2026-09-30', '3★ Star', 'Pullman Zamzam Makkah', '100m Clock Tower', '4 Nights Makkah', 'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600', 'Anwar Al Madinah Mövenpick', '150m Gates', '3 Nights Madinah', 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600', NULL, NULL, NULL, NULL, 'Shared AC Bus', '3 Meals Daily Included', 'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600', 'https://assets.mixkit.co/videos/preview/mixkit-makkah-kaaba-aerial-view-41527-large.mp4', 'Active'),
(2, 1, 'Standard Umrah Group Package', 'Standard', 'Umrah', 'STANDARD', 'Hyderabad', 'Telangana', 54500.00, 15, 30, 8, '2026-10-15', '4★ Star', 'Swissôtel Makkah', '200m Clock Tower', '4 Nights Makkah', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600', 'Pullman Nzam Madinah', '100m Gates', '4 Nights Madinah', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600', NULL, NULL, NULL, NULL, 'Private Luxury Transit', '3 Meals Daily Included', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600', 'https://assets.mixkit.co/videos/preview/mixkit-makkah-kaaba-aerial-view-41527-large.mp4', 'Active'),
(3, 1, 'Chennai Special Umrah Package', 'Standard', 'Umrah', 'STANDARD', 'Chennai', 'Tamil Nadu', 56999.00, 14, 25, 8, '2026-10-20', '4★ Star', 'Makkah Hotel & Towers', '150m Haram Access', '4 Nights Makkah', 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600', 'Frontel Al Harithia Madinah', '120m Gates', '4 Nights Madinah', 'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600', NULL, NULL, NULL, NULL, 'Private Luxury Transit', '3 Meals Daily Included', 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600', 'https://assets.mixkit.co/videos/preview/mixkit-makkah-kaaba-aerial-view-41527-large.mp4', 'Active'),
(4, 1, 'Premium Umrah Royal Package', 'Premium', 'Umrah', 'PREMIUM', 'Bengaluru', 'Karnataka', 119999.00, 12, 20, 10, '2026-11-01', '5★ Star', 'Raffles Makkah Palace', 'Direct Haram Front View', '5 Nights Makkah', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600', 'Oberoi Madinah', 'Direct Gate Access', '5 Nights Madinah', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=600', NULL, NULL, NULL, NULL, 'Haramain Express Bullet Train', 'Executive Buffet Included', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600', 'https://assets.mixkit.co/videos/preview/mixkit-makkah-kaaba-aerial-view-41527-large.mp4', 'Active'),
(5, 1, 'Deluxe Executive Suite Package', 'Deluxe', 'Umrah', 'DELUXE', 'New Delhi', 'Delhi', 159999.00, 0, 20, 10, '2026-11-15', '5★ Star', 'Fairmont Makkah Clock Royal', 'Clock Tower Suite Access', '5 Nights Makkah', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=600', 'Dar Al Taqwa Madinah', '50m Gate Access', '5 Nights Madinah', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600', NULL, NULL, NULL, NULL, 'Private Luxury Transit', 'Executive Buffet Included', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=600', 'https://assets.mixkit.co/videos/preview/mixkit-makkah-kaaba-aerial-view-41527-large.mp4', 'SoldOut'),
(6, 1, 'Baghdad & Basra Ziyarat Package', 'Standard', 'Baghdad', 'ZIYARAT', 'Mumbai', 'Maharashtra', 64999.00, 10, 25, 10, '2026-10-25', '4★ Star', 'Grand Millennium Baghdad', '200m Sheikh Gilani RA Shrine', '3 Nights Baghdad', 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600', 'Al-Baraka Royal Karbala', '150m Imam Hussain AS Shrine', '3 Nights Karbala', 'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600', 'Dar Al-Kafil Najaf Hotel', '100m Imam Ali AS Shrine', '2 Nights Najaf', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600', 'Private Luxury Transit', '3 Meals Daily Included', 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600', 'https://assets.mixkit.co/videos/preview/mixkit-makkah-kaaba-aerial-view-41527-large.mp4', 'Active');

-- --------------------------------------------------------
-- 4. Day-Wise Package Itineraries Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `package_itineraries`;
CREATE TABLE `package_itineraries` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `package_id` INT(11) NOT NULL,
  `day_number` INT(11) NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `description` TEXT NOT NULL,
  `location` VARCHAR(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `package_id` (`package_id`),
  CONSTRAINT `fk_itinerary_package` FOREIGN KEY (`package_id`) REFERENCES `packages` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `package_itineraries` (`package_id`, `day_number`, `title`, `description`, `location`) VALUES
(1, 1, 'Departure & Arrival in Jeddah', 'Board flight from Mumbai to Jeddah. Transport to Makkah hotel & check-in.', 'Makkah'),
(1, 2, 'Perform First Sacred Umrah', 'Guided Tawaf & Sa\'i with experienced group Tour Guide.', 'Makkah'),
(1, 3, 'Makkah Ziyarat Tour', 'Visit Jabal al-Nour, Jabal Thawr, Mina, Arafat, and Muzdalifah.', 'Makkah'),
(1, 4, 'Departure to Madinah Munawwarah', 'Travel via luxury AC coach to Madinah Al-Munawwarah.', 'Madinah'),
(1, 5, 'Riad ul Jannah & Madinah Ziyarat', 'Pray at Prophet\'s Mosque (Riaz ul Jannah) & visit Mount Uhud.', 'Madinah');

-- --------------------------------------------------------
-- 5. Package Ziyarat Perks / Inclusions Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `ziyarat_perks`;
CREATE TABLE `ziyarat_perks` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `package_id` INT(11) NOT NULL,
  `perk_name` VARCHAR(100) NOT NULL,
  `is_included` TINYINT(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `package_id` (`package_id`),
  CONSTRAINT `fk_perks_package` FOREIGN KEY (`package_id`) REFERENCES `packages` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `ziyarat_perks` (`package_id`, `perk_name`, `is_included`) VALUES
(1, 'Direct Roundtrip Flights Included', 1),
(1, 'Saudi Tourist / Umrah E-Visa Included', 1),
(1, '3 Daily Meals (Buffet / Packed)', 1),
(1, 'Makkah & Madinah Ziyarat Bus Tour', 1),
(1, '5L Zamzam Water Bottle', 1),
(1, 'Complimentary Laundry Service', 1);

-- --------------------------------------------------------
-- 6. Pilgrim Enquiries / Leads Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `enquiries`;
CREATE TABLE `enquiries` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `package_id` INT(11) NOT NULL,
  `agency_id` INT(11) NOT NULL DEFAULT 1,
  `pilgrim_name` VARCHAR(150) NOT NULL,
  `mobile` VARCHAR(20) NOT NULL,
  `email` VARCHAR(100) DEFAULT NULL,
  `departure_city` VARCHAR(100) DEFAULT 'Mumbai',
  `travel_month` VARCHAR(50) DEFAULT 'October 2026',
  `pilgrims_count` INT(11) NOT NULL DEFAULT 2,
  `message` TEXT DEFAULT NULL,
  `status` ENUM('New','Contacted','Converted','Closed') NOT NULL DEFAULT 'New',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `package_id` (`package_id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_enquiries_package` FOREIGN KEY (`package_id`) REFERENCES `packages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_enquiries_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `enquiries` (`package_id`, `agency_id`, `pilgrim_name`, `mobile`, `email`, `departure_city`, `travel_month`, `pilgrims_count`, `message`, `status`) VALUES
(1, 1, 'Mohammed Farooq', '+91 98765 43210', 'farooq@gmail.com', 'Mumbai', 'October 2026', 2, 'Interested in Economy Super Saver package for 2 adults', 'New'),
(2, 1, 'Syed Ibrahim', '+91 91234 56789', 'ibrahim@yahoo.com', 'Hyderabad', 'November 2026', 4, 'Need family quad room sharing details', 'New'),
(6, 1, 'Abdul Rahim Khan', '+91 97112 23344', 'rahim.khan@gmail.com', 'Mumbai', 'October 2026', 3, 'Requesting Basra & Baghdad Ziyarat group quote', 'New');

-- --------------------------------------------------------
-- 7. Pilgrim Bookings Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `bookings`;
CREATE TABLE `bookings` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `package_id` INT(11) NOT NULL,
  `pilgrim_name` VARCHAR(150) NOT NULL,
  `mobile` VARCHAR(20) NOT NULL,
  `email` VARCHAR(100) DEFAULT NULL,
  `departure_city` VARCHAR(100) NOT NULL DEFAULT 'Mumbai',
  `travel_date` DATE NOT NULL,
  `room_sharing` VARCHAR(100) NOT NULL DEFAULT 'Quad Sharing (4 Pilgrims / Room)',
  `adults_count` INT(11) NOT NULL DEFAULT 1,
  `children_count` INT(11) NOT NULL DEFAULT 0,
  `booking_status` ENUM('Confirmed','Pending','Cancelled') NOT NULL DEFAULT 'Confirmed',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `package_id` (`package_id`),
  CONSTRAINT `fk_bookings_package` FOREIGN KEY (`package_id`) REFERENCES `packages` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `bookings` (`package_id`, `pilgrim_name`, `mobile`, `email`, `departure_city`, `travel_date`, `room_sharing`, `adults_count`, `children_count`, `booking_status`) VALUES
(1, 'Mohammed Farooq', '+91 98765 43210', 'farooq@gmail.com', 'Mumbai', '2026-09-15', 'Quad Sharing (4 Pilgrims / Room)', 2, 0, 'Confirmed'),
(2, 'Syed Ibrahim', '+91 91234 56789', 'ibrahim@yahoo.com', 'Hyderabad', '2026-10-01', 'Double Occupancy (2 Pilgrims / Room)', 2, 1, 'Confirmed'),
(6, 'Abdul Rahim Khan', '+91 97112 23344', 'rahim.khan@gmail.com', 'Mumbai', '2026-10-10', 'Triple Sharing (3 Pilgrims / Room)', 3, 0, 'Confirmed');

-- --------------------------------------------------------
-- 8. Agent Dashboard Metrics Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `agent_dashboard_metrics`;
CREATE TABLE `agent_dashboard_metrics` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `agency_id` INT(11) NOT NULL DEFAULT 1,
  `open_enquiries_count` INT(11) NOT NULL DEFAULT 48,
  `active_bookings_count` INT(11) NOT NULL DEFAULT 32,
  `total_package_views` INT(11) NOT NULL DEFAULT 1240,
  `weekly_lead_growth_pct` VARCHAR(20) DEFAULT '+12%',
  `monthly_view_growth_pct` VARCHAR(20) DEFAULT '+28%',
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_metrics_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `agent_dashboard_metrics` (`agency_id`, `open_enquiries_count`, `active_bookings_count`, `total_package_views`, `weekly_lead_growth_pct`, `monthly_view_growth_pct`) VALUES
(1, 48, 32, 1240, '+12%', '+28%');

-- --------------------------------------------------------
-- 9. State-Wise Package Views Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `state_views`;
CREATE TABLE `state_views` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `agency_id` INT(11) NOT NULL DEFAULT 1,
  `state_name` VARCHAR(100) NOT NULL,
  `views_count` INT(11) NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_stateviews_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `state_views` (`agency_id`, `state_name`, `views_count`) VALUES
(1, 'Telangana', 420),
(1, 'Maharashtra', 350),
(1, 'Tamil Nadu', 210),
(1, 'Karnataka', 160),
(1, 'Delhi', 100);

-- --------------------------------------------------------
-- 10. Monthly Booking Trends Table (For Bar Graph)
-- --------------------------------------------------------
DROP TABLE IF EXISTS `monthly_booking_trends`;
CREATE TABLE `monthly_booking_trends` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `agency_id` INT(11) NOT NULL DEFAULT 1,
  `month_code` VARCHAR(10) NOT NULL,
  `month_name` VARCHAR(20) NOT NULL,
  `bookings_count` INT(11) NOT NULL DEFAULT 0,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_trends_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `monthly_booking_trends` (`agency_id`, `month_code`, `month_name`, `bookings_count`) VALUES
(1, 'Jan', 'January', 18),
(1, 'Feb', 'February', 22),
(1, 'Mar', 'March', 35),
(1, 'Apr', 'April', 40),
(1, 'May', 'May', 28),
(1, 'Jun', 'June', 30),
(1, 'Jul', 'July', 45),
(1, 'Aug', 'August', 52),
(1, 'Sep', 'September', 48),
(1, 'Oct', 'October', 60),
(1, 'Nov', 'November', 55),
(1, 'Dec', 'December', 65);

-- --------------------------------------------------------
-- 11. Agent Conversion & Analytics Table
-- --------------------------------------------------------
DROP TABLE IF EXISTS `agent_analytics`;
CREATE TABLE `agent_analytics` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `agency_id` INT(11) NOT NULL DEFAULT 1,
  `conversion_rate_pct` DECIMAL(5,2) DEFAULT 18.50,
  `avg_response_time_minutes` INT(11) DEFAULT 15,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `agency_id` (`agency_id`),
  CONSTRAINT `fk_analytics_agency` FOREIGN KEY (`agency_id`) REFERENCES `agencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `agent_analytics` (`agency_id`, `conversion_rate_pct`, `avg_response_time_minutes`) VALUES
(1, 18.50, 15);
