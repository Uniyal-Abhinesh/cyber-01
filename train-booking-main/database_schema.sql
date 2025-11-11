-- Train Booking System Database Schema

-- Create database
CREATE DATABASE IF NOT EXISTS train;
USE train;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Stations table
CREATE TABLE IF NOT EXISTS stations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    station_code VARCHAR(10) UNIQUE NOT NULL,
    station_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
);

-- Station connections table (for route finding)
CREATE TABLE IF NOT EXISTS station_connections (
    id INT AUTO_INCREMENT PRIMARY KEY,
    from_station_id INT NOT NULL,
    to_station_id INT NOT NULL,
    distance DECIMAL(10, 2) NOT NULL,
    travel_time INT NOT NULL COMMENT 'Time in minutes',
    FOREIGN KEY (from_station_id) REFERENCES stations(id) ON DELETE CASCADE,
    FOREIGN KEY (to_station_id) REFERENCES stations(id) ON DELETE CASCADE,
    UNIQUE KEY unique_connection (from_station_id, to_station_id)
);

-- Trains table
CREATE TABLE IF NOT EXISTS trains (
    id INT AUTO_INCREMENT PRIMARY KEY,
    train_number VARCHAR(20) UNIQUE NOT NULL,
    train_name VARCHAR(100) NOT NULL,
    train_type VARCHAR(50) NOT NULL COMMENT 'Express, Superfast, etc.'
);

-- Train routes table (stations that a train passes through)
CREATE TABLE IF NOT EXISTS train_routes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    train_id INT NOT NULL,
    station_id INT NOT NULL,
    sequence_number INT NOT NULL,
    arrival_time TIME,
    departure_time TIME,
    fare_from_source DECIMAL(10, 2) DEFAULT 0,
    FOREIGN KEY (train_id) REFERENCES trains(id) ON DELETE CASCADE,
    FOREIGN KEY (station_id) REFERENCES stations(id) ON DELETE CASCADE,
    UNIQUE KEY unique_train_station (train_id, station_id),
    INDEX idx_train_sequence (train_id, sequence_number)
);

-- Tickets table
CREATE TABLE IF NOT EXISTS tickets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    passenger_name VARCHAR(100) NOT NULL,
    train_id INT NOT NULL,
    source_station_id INT NOT NULL,
    destination_station_id INT NOT NULL,
    journey_date DATE NOT NULL,
    seat_number VARCHAR(10) NOT NULL,
    fare DECIMAL(10, 2) NOT NULL,
    status VARCHAR(20) DEFAULT 'Confirmed',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (train_id) REFERENCES trains(id) ON DELETE CASCADE,
    FOREIGN KEY (source_station_id) REFERENCES stations(id) ON DELETE CASCADE,
    FOREIGN KEY (destination_station_id) REFERENCES stations(id) ON DELETE CASCADE
);

-- Insert sample stations
INSERT INTO stations (station_code, station_name, city) VALUES
('NDLS', 'New Delhi', 'Delhi'),
('MUMB', 'Mumbai Central', 'Mumbai'),
('KOLK', 'Howrah', 'Kolkata'),
('CHEN', 'Chennai Central', 'Chennai'),
('BANG', 'Bangalore City', 'Bangalore'),
('HYBD', 'Hyderabad Deccan', 'Hyderabad'),
('AHMD', 'Ahmedabad', 'Ahmedabad'),
('PUNE', 'Pune Junction', 'Pune'),
('JAIP', 'Jaipur', 'Jaipur'),
('LKNO', 'Lucknow', 'Lucknow')
ON DUPLICATE KEY UPDATE station_name=VALUES(station_name);

-- Clear existing connections to avoid duplicates
DELETE FROM station_connections;

-- Insert sample station connections (creating a network)
INSERT INTO station_connections (from_station_id, to_station_id, distance, travel_time) VALUES
-- Delhi to other cities
(1, 2, 1384, 1440), -- Delhi to Mumbai
(1, 5, 2150, 2160), -- Delhi to Bangalore
(1, 9, 304, 360),   -- Delhi to Jaipur
(1, 10, 555, 600),  -- Delhi to Lucknow
-- Mumbai connections
(2, 7, 530, 600),   -- Mumbai to Ahmedabad
(2, 8, 192, 240),   -- Mumbai to Pune
(2, 6, 711, 840),   -- Mumbai to Hyderabad
-- Bangalore connections
(5, 4, 362, 420),   -- Bangalore to Chennai
(5, 6, 569, 660),   -- Bangalore to Hyderabad
-- Kolkata connections
(3, 10, 1012, 1200), -- Kolkata to Lucknow
(3, 4, 1659, 1680), -- Kolkata to Chennai
-- Other connections
(6, 4, 715, 840),   -- Hyderabad to Chennai
(7, 9, 654, 720),   -- Ahmedabad to Jaipur
(8, 5, 849, 960);   -- Pune to Bangalore

-- Insert bidirectional connections (reverse routes)
-- Create reverse connections for all existing connections
INSERT INTO station_connections (from_station_id, to_station_id, distance, travel_time)
SELECT to_station_id, from_station_id, distance, travel_time
FROM (
    SELECT from_station_id, to_station_id, distance, travel_time 
    FROM station_connections
) AS temp
WHERE NOT EXISTS (
    SELECT 1 FROM station_connections sc 
    WHERE sc.from_station_id = temp.to_station_id 
    AND sc.to_station_id = temp.from_station_id
);

-- Insert sample trains (ignore duplicates)
INSERT INTO trains (train_number, train_name, train_type) VALUES
('12301', 'Rajdhani Express', 'Superfast'),
('12302', 'Rajdhani Express', 'Superfast'),
('12951', 'Mumbai Rajdhani', 'Superfast'),
('12952', 'Mumbai Rajdhani', 'Superfast'),
('12259', 'Bangalore Rajdhani', 'Superfast'),
('12260', 'Bangalore Rajdhani', 'Superfast'),
('12621', 'Tamil Nadu Express', 'Express'),
('12622', 'Tamil Nadu Express', 'Express'),
('12001', 'Shatabdi Express', 'Superfast'),
('12002', 'Shatabdi Express', 'Superfast')
ON DUPLICATE KEY UPDATE train_name=VALUES(train_name);

-- Clear existing train routes
DELETE FROM train_routes;

-- Insert train routes (sample route for Rajdhani Express: Delhi to Mumbai)
INSERT INTO train_routes (train_id, station_id, sequence_number, arrival_time, departure_time, fare_from_source) VALUES
-- Train 1: Delhi to Mumbai Rajdhani (12301)
(1, 1, 1, NULL, '16:00:00', 0),      -- Delhi
(1, 9, 2, '20:30:00', '20:35:00', 500), -- Jaipur
(1, 7, 3, '02:30:00', '02:35:00', 1200), -- Ahmedabad
(1, 8, 4, '06:00:00', '06:05:00', 1500), -- Pune
(1, 2, 5, '08:30:00', NULL, 1800),   -- Mumbai

-- Train 3: Mumbai to Delhi Rajdhani (12951)
(3, 2, 1, NULL, '16:30:00', 0),      -- Mumbai
(3, 8, 2, '19:00:00', '19:05:00', 400), -- Pune
(3, 7, 3, '22:30:00', '22:35:00', 800), -- Ahmedabad
(3, 9, 4, '04:30:00', '04:35:00', 1400), -- Jaipur
(3, 1, 5, '09:00:00', NULL, 1800),   -- Delhi

-- Train 5: Delhi to Bangalore Rajdhani (12259)
(5, 1, 1, NULL, '20:00:00', 0),      -- Delhi
(5, 10, 2, '06:00:00', '06:05:00', 800), -- Lucknow
(5, 6, 3, '14:00:00', '14:10:00', 2000), -- Hyderabad
(5, 5, 4, '18:30:00', NULL, 2500),   -- Bangalore

-- Train 7: Chennai to Delhi Tamil Nadu Express (12621)
(7, 4, 1, NULL, '22:00:00', 0),      -- Chennai
(7, 5, 2, '06:00:00', '06:10:00', 600), -- Bangalore
(7, 6, 3, '12:00:00', '12:10:00', 1200), -- Hyderabad
(7, 1, 4, '06:00:00', NULL, 2500);   -- Delhi

-- Create additional indexes for better performance
-- Note: These indexes may already exist if you're re-running this script
-- If you get an error about duplicate indexes, you can safely ignore it or drop the database first

-- Create index on username for faster ticket queries
-- (Skip if index already exists - check your MySQL version compatibility)
-- CREATE INDEX idx_tickets_username ON tickets(username);
-- CREATE INDEX idx_tickets_journey_date ON tickets(journey_date);
