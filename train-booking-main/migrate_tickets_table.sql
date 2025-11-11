-- Migration script to update tickets table to match the application schema

USE train;

-- Add missing columns if they don't exist
ALTER TABLE tickets 
ADD COLUMN IF NOT EXISTS passenger_name VARCHAR(100),
ADD COLUMN IF NOT EXISTS journey_date DATE,
ADD COLUMN IF NOT EXISTS seat_number VARCHAR(10),
ADD COLUMN IF NOT EXISTS fare DECIMAL(10,2) DEFAULT 0,
ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'Confirmed';

-- Rename columns to match expected schema (if they exist with old names)
-- Note: MySQL doesn't support IF EXISTS for ALTER TABLE, so we need to check manually
-- If source_station exists, rename it to source_station_id
-- If destination_station exists, rename it to destination_station_id

-- Add username column if user_id exists (we'll populate it from users table)
ALTER TABLE tickets 
ADD COLUMN IF NOT EXISTS username VARCHAR(50);

-- Update username from users table based on user_id
UPDATE tickets t
JOIN users u ON t.user_id = u.id
SET t.username = u.username
WHERE t.username IS NULL AND t.user_id IS NOT NULL;

-- Note: After migration, you may want to drop user_id column if you're only using username
-- But we'll keep both for now to maintain compatibility

