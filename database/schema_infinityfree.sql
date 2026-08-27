-- Tourism Management System - Hotel Management (Group 6)
-- Database Schema for MySQL
-- MODIFIED FOR INFINITYFREE SHARED HOSTING
-- (Removed DROP DATABASE, CREATE DATABASE, and USE commands)

-- =====================================================
-- USERS TABLE
-- =====================================================
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'manager', 'customer', 'tour_guide') DEFAULT 'customer',
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    phone VARCHAR(20),
    professional_details TEXT,
    session_token VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================
-- HOTELS TABLE
-- =====================================================
CREATE TABLE hotels (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    address VARCHAR(500),
    city VARCHAR(100),
    country VARCHAR(100),
    star_rating INT DEFAULT 3,
    image_url VARCHAR(500),
    contact_email VARCHAR(255),
    contact_phone VARCHAR(20),
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================
-- ROOM TYPES TABLE
-- =====================================================
CREATE TABLE room_types (
    id INT PRIMARY KEY AUTO_INCREMENT,
    hotel_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    base_price DECIMAL(10,2) NOT NULL,
    max_occupancy INT DEFAULT 2,
    image_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================
-- ROOMS TABLE
-- =====================================================
CREATE TABLE rooms (
    id INT PRIMARY KEY AUTO_INCREMENT,
    hotel_id INT NOT NULL,
    room_type_id INT NOT NULL,
    room_number VARCHAR(20) NOT NULL,
    floor INT DEFAULT 1,
    status ENUM('available', 'occupied', 'maintenance') DEFAULT 'available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
    FOREIGN KEY (room_type_id) REFERENCES room_types(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================
-- AMENITIES TABLE
-- =====================================================
CREATE TABLE amenities (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    icon VARCHAR(50),
    description TEXT
) ENGINE=InnoDB;

-- =====================================================
-- HOTEL AMENITIES JUNCTION TABLE
-- =====================================================
CREATE TABLE hotel_amenities (
    hotel_id INT NOT NULL,
    amenity_id INT NOT NULL,
    PRIMARY KEY (hotel_id, amenity_id),
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
    FOREIGN KEY (amenity_id) REFERENCES amenities(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================
-- BOOKINGS TABLE
-- =====================================================
CREATE TABLE bookings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    hotel_id INT NOT NULL,
    room_id INT NOT NULL,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    guests INT DEFAULT 1,
    total_price DECIMAL(10,2),
    status ENUM('pending', 'confirmed', 'cancelled', 'completed') DEFAULT 'pending',
    special_requests TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (hotel_id) REFERENCES hotels(id),
    FOREIGN KEY (room_id) REFERENCES rooms(id)
) ENGINE=InnoDB;

-- =====================================================
-- VISITOR STATISTICS TABLE
-- =====================================================
CREATE TABLE visitor_stats (
    id INT PRIMARY KEY AUTO_INCREMENT,
    page VARCHAR(100),
    visit_date DATE,
    visit_count INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- =====================================================
-- INSERT DEFAULT DATA
-- =====================================================

-- Insert default admin user (password: password)
INSERT INTO users (email, password, role, first_name, last_name) VALUES 
('admin@hotel.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 'System', 'Administrator');

-- Insert default amenities
INSERT INTO amenities (name, icon, description) VALUES 
('WiFi', 'wifi', 'High-speed wireless internet'),
('Pool', 'pool', 'Swimming pool access'),
('Spa', 'spa', 'Spa and wellness center'),
('Gym', 'fitness_center', 'Fitness center access'),
('Restaurant', 'restaurant', 'On-site restaurant'),
('Room Service', 'room_service', '24/7 room service'),
('Parking', 'local_parking', 'Free parking'),
('Bar', 'local_bar', 'On-site bar and lounge'),
('Conference Room', 'meeting_room', 'Business conference facilities'),
('Airport Shuttle', 'airport_shuttle', 'Airport transfer service');

-- Insert sample hotels (reduced set for faster import)
INSERT INTO hotels (name, description, address, city, country, star_rating, image_url, contact_email, contact_phone) VALUES 
('The Grand Palace Hotel', 'Experience luxury at its finest in our 5-star property featuring stunning ocean views.', '123 Ocean Drive', 'Maldives', 'Maldives', 5, 'https://images.unsplash.com/photo-1573843981267-be1999ff37cd?w=800', 'info@grandpalace.com', '+960 123-4567'),
('Santorini Blue Resort', 'Perched on the cliffs of Santorini with breathtaking sunset views.', '45 Caldera View', 'Santorini', 'Greece', 5, 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800', 'info@santoriniblue.com', '+30 22860-12345'),
('Ethiopian Heritage Lodge', 'Boutique lodge surrounded by the beautiful Simien Mountains.', '78 Mountain Road', 'Gondar', 'Ethiopia', 4, 'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800', 'info@ethiopianlodge.com', '+251 58-111-2233'),
('Dubai Skyline Suites', 'Ultra-modern luxury suites with panoramic views of Dubai skyline.', '1 Sheikh Zayed Road', 'Dubai', 'UAE', 5, 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800', 'info@dubaiskyline.com', '+971 4-555-6789'),
('Paris Le Magnifique', 'Elegant Parisian hotel steps away from the Eiffel Tower.', '15 Avenue Montaigne', 'Paris', 'France', 5, 'https://images.unsplash.com/photo-1499856871958-5b9627545d1a?w=800', 'info@lemagnifique.com', '+33 1-42-99-8800'),
('Bali Tropical Paradise', 'Serene tropical retreat with private villas and rice terrace views.', '88 Ubud Paradise Lane', 'Ubud', 'Indonesia', 4, 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800', 'info@balitropical.com', '+62 361-975-123'),
('London Royal Crown', 'Historic luxury hotel near Buckingham Palace.', '10 Park Lane', 'London', 'United Kingdom', 5, 'https://images.unsplash.com/photo-1529290130-4ca3753253ae?w=800', 'info@royalcrown.co.uk', '+44 20-7123-4567'),
('Tokyo Imperial Gardens', 'Modern Japanese hospitality meets traditional elegance.', '1-1-1 Marunouchi', 'Tokyo', 'Japan', 5, 'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800', 'info@tokyoimperial.jp', '+81 3-5555-1234'),
('Sydney Harbor Vista', 'Wake up to stunning views of the Sydney Opera House.', '25 Circular Quay', 'Sydney', 'Australia', 5, 'https://images.unsplash.com/photo-1506973035872-a4ec16b8e8d9?w=800', 'info@harborvista.com.au', '+61 2-9123-4567'),
('The Manhattan Grand', 'Iconic luxury hotel with stunning Central Park views.', '768 Fifth Avenue', 'New York', 'USA', 5, 'https://images.unsplash.com/photo-1534430480872-3498386e7856?w=800', 'info@manhattangrand.com', '+1 212-555-0100');

-- Insert room types for the hotels
INSERT INTO room_types (hotel_id, name, description, base_price, max_occupancy, image_url) VALUES 
(1, 'Ocean View Suite', 'Luxurious suite with panoramic ocean views', 850.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(1, 'Overwater Villa', 'Private villa over crystal clear waters', 1500.00, 4, 'https://images.unsplash.com/photo-1439130490301-25e322d88054?w=800'),
(2, 'Caldera View Suite', 'Suite with stunning caldera views', 550.00, 2, 'https://images.unsplash.com/photo-1602002418082-a4443e081dd1?w=800'),
(2, 'Cave Suite', 'Traditional cave suite carved into rock', 450.00, 2, 'https://images.unsplash.com/photo-1615571022219-eb45cf7faa9d?w=800'),
(3, 'Mountain View Room', 'Comfortable room with mountain views', 180.00, 2, 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=800'),
(3, 'Heritage Suite', 'Spacious suite with traditional decor', 280.00, 4, 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=800'),
(4, 'City View Suite', 'Modern suite with Dubai skyline views', 750.00, 2, 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800'),
(4, 'Burj Khalifa View Penthouse', 'Penthouse with Burj Khalifa views', 2500.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
(5, 'Classic Parisian Room', 'Elegant room with French decor', 450.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(5, 'Eiffel Tower Suite', 'Suite with Eiffel Tower views', 950.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(6, 'Garden Villa', 'Private villa with garden views', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(6, 'Rice Terrace Suite', 'Suite overlooking rice terraces', 420.00, 4, 'https://images.unsplash.com/photo-1605346434674-a440ca4dc4c0?w=800'),
(7, 'Royal Suite', 'Elegant suite with royal decor', 680.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(7, 'Park View Room', 'Room overlooking Hyde Park', 520.00, 2, 'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?w=800'),
(8, 'Traditional Japanese Room', 'Tatami room with futon bedding', 380.00, 2, 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=800'),
(8, 'Imperial Suite', 'Luxurious suite with garden views', 750.00, 4, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(9, 'Opera House View Suite', 'Suite with Sydney Opera House views', 620.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(9, 'Harbor Bridge Penthouse', 'Penthouse with harbor views', 1200.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
(10, 'Central Park View Suite', 'Suite overlooking Central Park', 850.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(10, 'Manhattan Penthouse', 'Luxury penthouse with skyline views', 2200.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800');

-- Insert rooms for each room type
INSERT INTO rooms (hotel_id, room_type_id, room_number, floor, status) VALUES 
(1, 1, '101', 1, 'available'), (1, 1, '102', 1, 'available'), (1, 1, '103', 1, 'occupied'),
(1, 2, 'OW1', 1, 'available'), (1, 2, 'OW2', 1, 'available'),
(2, 3, '201', 2, 'available'), (2, 3, '202', 2, 'available'),
(2, 4, 'CV1', 1, 'available'), (2, 4, 'CV2', 1, 'available'),
(3, 5, '101', 1, 'available'), (3, 5, '102', 1, 'available'),
(3, 6, '201', 2, 'available'), (3, 6, '202', 2, 'occupied'),
(4, 7, '501', 5, 'available'), (4, 7, '502', 5, 'available'),
(4, 8, 'PH1', 50, 'available'),
(5, 9, '101', 1, 'available'), (5, 9, '102', 1, 'occupied'),
(5, 10, '501', 5, 'available'), (5, 10, '502', 5, 'available'),
(6, 11, 'GV1', 1, 'available'), (6, 11, 'GV2', 1, 'available'),
(6, 12, 'RT1', 1, 'available'), (6, 12, 'RT2', 1, 'available'),
(7, 13, '301', 3, 'available'), (7, 13, '302', 3, 'available'),
(7, 14, '201', 2, 'available'), (7, 14, '202', 2, 'available'),
(8, 15, '101', 1, 'available'), (8, 15, '102', 1, 'available'),
(8, 16, '501', 5, 'available'), (8, 16, '502', 5, 'available'),
(9, 17, '701', 7, 'available'), (9, 17, '702', 7, 'available'),
(9, 18, 'PH1', 20, 'available'),
(10, 19, '1001', 10, 'available'), (10, 19, '1002', 10, 'available'),
(10, 20, 'PH1', 40, 'available');

-- Link amenities to hotels
INSERT INTO hotel_amenities (hotel_id, amenity_id) VALUES 
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6), (1, 7), (1, 10),
(2, 1), (2, 2), (2, 3), (2, 5), (2, 6), (2, 8),
(3, 1), (3, 5), (3, 7), (3, 9),
(4, 1), (4, 2), (4, 3), (4, 4), (4, 5), (4, 6), (4, 7), (4, 8), (4, 9), (4, 10),
(5, 1), (5, 3), (5, 5), (5, 6), (5, 7), (5, 8), (5, 9),
(6, 1), (6, 2), (6, 3), (6, 5), (6, 6), (6, 7),
(7, 1), (7, 3), (7, 4), (7, 5), (7, 6), (7, 7), (7, 8), (7, 9),
(8, 1), (8, 3), (8, 4), (8, 5), (8, 6), (8, 9),
(9, 1), (9, 2), (9, 4), (9, 5), (9, 6), (9, 7), (9, 8), (9, 10),
(10, 1), (10, 2), (10, 3), (10, 4), (10, 5), (10, 6), (10, 7), (10, 8), (10, 9);

-- Insert a sample customer (password: password)
INSERT INTO users (email, password, role, first_name, last_name, phone) VALUES 
('customer@test.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 'John', 'Doe', '+1-555-123-4567');
