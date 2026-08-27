-- Add 'reserved' status to rooms table for future confirmed bookings
-- This allows rooms to show when they have upcoming reservations

ALTER TABLE rooms
MODIFY COLUMN status ENUM('available', 'occupied', 'reserved', 'maintenance') DEFAULT 'available';
