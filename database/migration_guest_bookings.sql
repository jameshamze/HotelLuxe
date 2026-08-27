-- Migration: Add Guest Booking Support
-- Tourism Management System - Hotel Management (Group 6)
-- Purpose: Allow external services to create bookings without user accounts

-- Modify user_id to allow NULL for guest bookings
ALTER TABLE bookings MODIFY COLUMN user_id INT NULL;

-- Add guest booking fields
ALTER TABLE bookings ADD COLUMN guest_name VARCHAR(100) NULL;
ALTER TABLE bookings ADD COLUMN guest_email VARCHAR(100) NULL;
ALTER TABLE bookings ADD COLUMN guest_phone VARCHAR(20) NULL;
ALTER TABLE bookings ADD COLUMN service_reference VARCHAR(100) NULL;

-- Add indexes for lookups
CREATE INDEX idx_service_reference ON bookings(service_reference);
CREATE INDEX idx_guest_email ON bookings(guest_email);
