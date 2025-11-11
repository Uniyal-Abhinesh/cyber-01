-- Add missing columns to tickets table
USE train;

-- Add passenger_name column
ALTER TABLE tickets ADD COLUMN passenger_name VARCHAR(100);

-- Add journey_date column  
ALTER TABLE tickets ADD COLUMN journey_date DATE;

-- Add seat_number column
ALTER TABLE tickets ADD COLUMN seat_number VARCHAR(10);

-- Add fare column
ALTER TABLE tickets ADD COLUMN fare DECIMAL(10,2) DEFAULT 0;

-- Add status column
ALTER TABLE tickets ADD COLUMN status VARCHAR(20) DEFAULT 'Confirmed';

-- Add username column
ALTER TABLE tickets ADD COLUMN username VARCHAR(50);

-- Rename source_station to source_station_id if it exists
ALTER TABLE tickets CHANGE COLUMN source_station source_station_id INT;

-- Rename destination_station to destination_station_id if it exists  
ALTER TABLE tickets CHANGE COLUMN destination_station destination_station_id INT;

-- Update username from users table based on user_id
UPDATE tickets t
JOIN users u ON t.user_id = u.id
SET t.username = u.username
WHERE t.username IS NULL;

