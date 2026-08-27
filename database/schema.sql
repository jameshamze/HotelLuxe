-- Tourism Management System - Hotel Management (Group 6)
-- Database Schema for MySQL

-- Drop database if exists and create new
DROP DATABASE IF EXISTS tourism_hotel_management;
CREATE DATABASE tourism_hotel_management;
USE tourism_hotel_management;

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

-- Insert hotel manager (password: password)
INSERT INTO users (email, password, role, first_name, last_name, phone) VALUES 
('manager@hotel.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager', 'Hotel', 'Manager', '+1-555-100-2000');

-- Insert tour guide (password: password)
INSERT INTO users (email, password, role, first_name, last_name, phone, professional_details) VALUES 
('guide@hotel.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'tour_guide', 'Alex', 'Guide', '+1-555-300-4000', 'Certified tour guide with 5 years experience in cultural and adventure tours.');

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

-- Insert sample hotels with verified real hotel photos
INSERT INTO hotels (name, description, address, city, country, star_rating, image_url, contact_email, contact_phone) VALUES 
-- Maldives - Overwater villa resort
('The Grand Palace Hotel', 'Experience luxury at its finest in our 5-star property featuring stunning ocean views and world-class amenities.', '123 Ocean Drive', 'Maldives', 'Maldives', 5, 'https://images.unsplash.com/photo-1573843981267-be1999ff37cd?w=800', 'info@grandpalace.com', '+960 123-4567'),
-- Santorini - White cliff resort with caldera view
('Santorini Blue Resort', 'Perched on the cliffs of Santorini, our resort offers breathtaking sunset views and authentic Greek hospitality.', '45 Caldera View', 'Santorini', 'Greece', 5, 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800', 'info@santoriniblue.com', '+30 22860-12345'),
-- Ethiopia - Mountain lodge
('Ethiopian Heritage Lodge', 'Discover the rich culture of Ethiopia in our boutique lodge surrounded by the beautiful Simien Mountains.', '78 Mountain Road', 'Gondar', 'Ethiopia', 4, 'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800', 'info@ethiopianlodge.com', '+251 58-111-2233'),
-- Dubai - Luxury hotel with city skyline
('Dubai Skyline Suites', 'Ultra-modern luxury suites with panoramic views of the Dubai skyline and Burj Khalifa.', '1 Sheikh Zayed Road', 'Dubai', 'UAE', 5, 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=800', 'info@dubaiskyline.com', '+971 4-555-6789'),
-- Paris - Classic Parisian hotel
('Paris Le Magnifique', 'Elegant Parisian hotel in the heart of the city, steps away from the Eiffel Tower and Champs-Élysées.', '15 Avenue Montaigne', 'Paris', 'France', 5, 'https://images.unsplash.com/photo-1499856871958-5b9627545d1a?w=800', 'info@lemagnifique.com', '+33 1-42-99-8800'),
-- Bali - Tropical villa with infinity pool
('Bali Tropical Paradise', 'A serene tropical retreat with private villas, infinity pools, and lush rice terrace views.', '88 Ubud Paradise Lane', 'Ubud', 'Indonesia', 4, 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800', 'info@balitropical.com', '+62 361-975-123'),
-- London - Historic luxury hotel
('London Royal Crown', 'Historic luxury hotel near Buckingham Palace offering quintessential British elegance and service.', '10 Park Lane', 'London', 'United Kingdom', 5, 'https://images.unsplash.com/photo-1529290130-4ca3753253ae?w=800', 'info@royalcrown.co.uk', '+44 20-7123-4567'),
-- Tokyo - Modern Japanese hotel
('Tokyo Imperial Gardens', 'Modern Japanese hospitality meets traditional elegance in the heart of Tokyo.', '1-1-1 Marunouchi', 'Tokyo', 'Japan', 5, 'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800', 'info@tokyoimperial.jp', '+81 3-5555-1234'),
-- Sydney - Harbor view hotel
('Sydney Harbor Vista', 'Wake up to stunning views of the Sydney Opera House and Harbor Bridge at this waterfront gem.', '25 Circular Quay', 'Sydney', 'Australia', 5, 'https://images.unsplash.com/photo-1506973035872-a4ec16b8e8d9?w=800', 'info@harborvista.com.au', '+61 2-9123-4567'),
-- New York - Manhattan hotel
('The Manhattan Grand', 'Iconic luxury hotel in the heart of Manhattan with stunning Central Park views and world-class dining.', '768 Fifth Avenue', 'New York', 'USA', 5, 'https://images.unsplash.com/photo-1534430480872-3498386e7856?w=800', 'info@manhattangrand.com', '+1 212-555-0100'),
-- New York - Boutique hotel
('Brooklyn Heights Boutique', 'Trendy boutique hotel in Brooklyn with industrial-chic design and Manhattan skyline views.', '123 Atlantic Avenue', 'New York', 'USA', 4, 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800', 'info@brooklynheights.com', '+1 718-555-0200'),
-- Venice - Grand Canal palazzo
('Venetian Palace Hotel', 'Historic palazzo on the Grand Canal offering authentic Venetian luxury and gondola service.', 'San Marco 1234', 'Venice', 'Italy', 5, 'https://images.unsplash.com/photo-1514890547357-a9ee288728e0?w=800', 'info@venetianpalace.it', '+39 041-555-1234'),
-- Venice - Historic hotel
('Ca Sagredo Grand', 'Elegant 15th-century palace hotel featuring original frescoes and canal-side dining.', 'Campo Santa Sofia', 'Venice', 'Italy', 5, 'https://images.unsplash.com/photo-1533929736458-ca588d08c8be?w=800', 'info@casagredo.it', '+39 041-555-5678'),
-- Cape Town - Table Mountain lodge
('Table Mountain Lodge', 'Breathtaking lodge at the foot of Table Mountain with panoramic ocean and mountain views.', '100 Kloof Road', 'Cape Town', 'South Africa', 5, 'https://images.unsplash.com/photo-1580060839134-75a5edca2e99?w=800', 'info@tablemountainlodge.co.za', '+27 21-555-0100'),
-- Cape Town - Waterfront hotel
('V&A Waterfront Suites', 'Modern waterfront hotel with stunning harbor views and direct access to Cape Town attractions.', 'Dock Road', 'Cape Town', 'South Africa', 4, 'https://images.unsplash.com/photo-1576485290814-1c72aa4bbb8e?w=800', 'info@vawaterfront.co.za', '+27 21-555-0200'),
-- Marrakech - Traditional riad with courtyard
('Riad Al Mamoun', 'Authentic Moroccan riad with intricate tilework, courtyard gardens, and rooftop terrace dining.', '12 Derb Moulay', 'Marrakech', 'Morocco', 5, 'https://images.unsplash.com/photo-1539020140153-e479b8c22e70?w=800', 'info@riadalma.com', '+212 524-555-100'),
-- Marrakech - La Mamounia style palace
('La Mamounia Palace', 'Legendary palace hotel set in stunning gardens with world-renowned spa and Moroccan hospitality.', 'Avenue Bab Jdid', 'Marrakech', 'Morocco', 5, 'https://images.unsplash.com/photo-1590523741831-ab7e8b8f9c7f?w=800', 'info@mamounia.com', '+212 524-555-200'),
-- Singapore - Marina Bay Sands iconic view
('Marina Bay Sands', 'Iconic integrated resort with infinity pool overlooking Singapore skyline and world-class entertainment.', '10 Bayfront Avenue', 'Singapore', 'Singapore', 5, 'https://images.unsplash.com/photo-1525625293386-3f8f99389edd?w=800', 'info@marinabaysands.sg', '+65 6688-8888'),
-- Singapore - Colonial style hotel
('Raffles Singapore', 'Legendary colonial hotel offering timeless elegance and the birthplace of the Singapore Sling.', '1 Beach Road', 'Singapore', 'Singapore', 5, 'https://images.unsplash.com/photo-1565967511849-76a60a516170?w=800', 'info@raffles.sg', '+65 6337-1886'),
-- Rio - Beachfront palace
('Copacabana Palace', 'Iconic beachfront palace offering old-world glamour on the famous Copacabana beach.', 'Avenida Atlantica 1702', 'Rio de Janeiro', 'Brazil', 5, 'https://images.unsplash.com/photo-1483729558449-99ef09a8c325?w=800', 'info@copacabanapalace.com.br', '+55 21-2548-7070'),
-- Rio - Beach resort
('Ipanema Beach Resort', 'Modern resort with stunning views of Ipanema beach and the famous Two Brothers mountain.', 'Rua Vinícius de Moraes 39', 'Rio de Janeiro', 'Brazil', 4, 'https://images.unsplash.com/photo-1544551763-46a013bb70d5?w=800', 'info@ipanemaresort.com.br', '+55 21-2555-5000'),
-- Switzerland - Matterhorn view
('Zermatt Matterhorn Lodge', 'Alpine luxury lodge with direct Matterhorn views and ski-in/ski-out access.', 'Bahnhofstrasse 18', 'Zermatt', 'Switzerland', 5, 'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=800', 'info@zermattlodge.ch', '+41 27-555-0100'),
-- Switzerland - Alpine resort
('St. Moritz Grand', 'Legendary Swiss resort offering world-class skiing and timeless Alpine elegance.', 'Via Serlas 27', 'St. Moritz', 'Switzerland', 5, 'https://images.unsplash.com/photo-1548777123-e216912df7d8?w=800', 'info@stmoritzgrand.ch', '+41 81-555-0200'),
-- Turks & Caicos - Beach resort
('Turks & Caicos Oasis', 'Private beachfront resort on Grace Bay with crystal-clear turquoise waters and pristine beaches.', 'Grace Bay Road', 'Providenciales', 'Turks & Caicos', 5, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800', 'info@tcioasis.com', '+1 649-555-0100'),
-- Jamaica - Caribbean resort
('Jamaica Blue Lagoon', 'Tropical paradise resort featuring overwater bungalows and world-famous Jamaican hospitality.', 'North Coast Highway', 'Montego Bay', 'Jamaica', 4, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800', 'info@jamaicablue.com', '+1 876-555-0200'),
-- Phuket - Villa resort with infinity pool
('Phuket Royal Villa', 'Exclusive villa resort with private infinity pools overlooking the Andaman Sea.', '88 Kamala Beach Road', 'Phuket', 'Thailand', 5, 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800', 'info@phuketroyal.th', '+66 76-555-100'),
-- Bangkok - Riverside hotel
('Bangkok Riverside Palace', 'Sophisticated riverside hotel with traditional Thai architecture and modern luxury amenities.', '48 Charoenkrung Road', 'Bangkok', 'Thailand', 5, 'https://images.unsplash.com/photo-1508009603885-50cf7c579365?w=800', 'info@bangkokriverside.th', '+66 2-555-200'),
-- Fiji - Island resort
('Fiji Pearl Resort', 'Private island resort with pristine beaches, coral reefs, and traditional Fijian hospitality.', 'Malolo Island', 'Fiji', 'Fiji', 5, 'https://images.unsplash.com/photo-1559628233-100c798642d4?w=800', 'info@fijipearl.com', '+679 555-0100'),
-- Iceland - Northern lights hotel
('Reykjavik Northern Lights', 'Modern Scandinavian hotel with glass-ceiling suites for Northern Lights viewing.', 'Laugavegur 22', 'Reykjavik', 'Iceland', 4, 'https://images.unsplash.com/photo-1504893524553-b855bce32c67?w=800', 'info@northernlightshotel.is', '+354 555-0100'),
-- Vienna - Imperial palace hotel
('Vienna Imperial Palace', 'Majestic palace hotel in the heart of Vienna with Hapsburg-era grandeur and modern comforts.', 'Kärntner Ring 16', 'Vienna', 'Austria', 5, 'https://images.unsplash.com/photo-1516550893923-42d28e5677af?w=800', 'info@viennaimperial.at', '+43 1-501-100'),
-- Barcelona - Modernist hotel
('Barcelona Gaudi Suites', 'Art Nouveau boutique hotel inspired by Gaudí with rooftop pool and Mediterranean views.', 'Passeig de Gràcia 73', 'Barcelona', 'Spain', 4, 'https://images.unsplash.com/photo-1583422409516-2895a77efded?w=800', 'info@gaudisuites.es', '+34 93-555-0100'),
-- Ibiza - Beach resort
('Ibiza Blue Heaven', 'Exclusive beach club resort offering legendary Mediterranean nightlife and pristine beaches.', 'Platja den Bossa', 'Ibiza', 'Spain', 5, 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800', 'info@ibizablue.es', '+34 971-555-0200'),
-- Cancun - Beach resort
('Cancun Caribbean Dreams', 'All-inclusive beachfront resort with turquoise waters and ancient Mayan cultural experiences.', 'Boulevard Kukulcan Km 9', 'Cancun', 'Mexico', 5, 'https://images.unsplash.com/photo-1552733407-5d5c46c3bb3b?w=800', 'info@cancundreams.mx', '+52 998-555-0100'),
-- Tulum - Eco resort
('Tulum Eco Resort', 'Sustainable luxury resort nestled in the jungle near ancient Mayan ruins and pristine beaches.', 'Carretera Tulum-Boca Paila', 'Tulum', 'Mexico', 4, 'https://images.unsplash.com/photo-1501555088652-021faa106b9b?w=800', 'info@tulumeco.mx', '+52 984-555-0200'),
-- Maui - Oceanfront resort
('Maui Pacific Paradise', 'Oceanfront resort with volcanic mountain views, world-class surfing, and Hawaiian traditions.', '3850 Wailea Alanui Drive', 'Maui', 'USA', 5, 'https://images.unsplash.com/photo-1542259009477-d625272157b7?w=800', 'info@mauipacific.com', '+1 808-555-0100'),
-- Hawaii - Waikiki Beach
('Waikiki Beach Grand', 'Iconic beachfront hotel on famous Waikiki Beach with Diamond Head views and aloha spirit.', '2199 Kalia Road', 'Honolulu', 'USA', 5, 'https://images.unsplash.com/photo-1507876466758-bc54f384809c?w=800', 'info@waikikibeach.com', '+1 808-555-0200'),
-- Hong Kong - Victoria Peak hotel
('Hong Kong Victoria Peak', 'Luxury hotel at Victoria Peak offering panoramic views of Hong Kong skyline and harbor.', 'The Peak Tower', 'Hong Kong', 'China', 5, 'https://images.unsplash.com/photo-1506973035872-a4ec16b8e8d9?w=800', 'info@hkvictoriapeak.hk', '+852 2555-0100'),
-- Hong Kong - Harbor view
('Kowloon Harbour Suites', 'Modern waterfront hotel with spectacular views of Hong Kong Island and Victoria Harbour.', 'Tsim Sha Tsui Promenade', 'Hong Kong', 'China', 4, 'https://images.unsplash.com/photo-1518780664697-55e3ad937233?w=800', 'info@kowloonharbour.hk', '+852 2555-0200'),
-- India - Taj Lake Palace Udaipur
('Taj Lake Palace', 'Majestic white marble palace floating on Lake Pichola, offering royal Rajasthani luxury.', 'Lake Pichola', 'Udaipur', 'India', 5, 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=800', 'info@tajlakepalace.in', '+91 294-555-0100'),
-- India - Mumbai hotel
('Mumbai Oberoi Grand', 'Sophisticated urban luxury hotel with Arabian Sea views and world-class dining.', 'Marine Drive', 'Mumbai', 'India', 5, 'https://images.unsplash.com/photo-1566552881560-0be862a7c445?w=800', 'info@oberoigrand.in', '+91 22-555-0200'),
-- Lisbon - Historic hotel
('Lisbon Alfama Palace', 'Boutique palace hotel in historic Alfama district with Tagus River views and fado performances.', 'Rua das Portas do Mar', 'Lisbon', 'Portugal', 4, 'https://images.unsplash.com/photo-1555881400-74d7acaacd8b?w=800', 'info@alfamapalace.pt', '+351 21-555-0100'),
-- Dubrovnik - Old town hotel
('Dubrovnik Old Town Suites', 'Elegant boutique hotel within medieval walls with panoramic Adriatic Sea views.', 'Stradun 15', 'Dubrovnik', 'Croatia', 5, 'https://images.unsplash.com/photo-1555990793-da11153b2473?w=800', 'info@dubrovniksuites.hr', '+385 20-555-0100'),
-- Cairo - Pyramids view hotel
('Cairo Pyramids View', 'Luxurious hotel with unparalleled views of the Great Pyramids of Giza and the Sphinx.', 'Alexandria Desert Road', 'Cairo', 'Egypt', 5, 'https://images.unsplash.com/photo-1503177119275-0aa32b3a9368?w=800', 'info@pyramidsview.eg', '+20 2-555-0100'),
-- Queenstown - Alpine resort
('Queenstown Alpine Resort', 'Spectacular lakefront resort surrounded by the Southern Alps with adventure activities.', '46 Frankton Road', 'Queenstown', 'New Zealand', 5, 'https://images.unsplash.com/photo-1467377791767-c929b5dc9a23?w=800', 'info@queenstownalpine.nz', '+64 3-555-0100'),
-- Seychelles - Beach paradise
('Seychelles Paradise Islands', 'Exclusive private island resort with pristine beaches and unique granite boulder formations.', 'La Digue Island', 'Seychelles', 'Seychelles', 5, 'https://images.unsplash.com/photo-1589979481223-deb893043163?w=800', 'info@seychellesparadise.sc', '+248 555-0100'),
-- Norway - Fjord lodge
('Bergen Fjord Lodge', 'Traditional Norwegian lodge with stunning fjord views and Northern Lights experiences.', 'Bryggen 10', 'Bergen', 'Norway', 4, 'https://images.unsplash.com/photo-1507272931001-fc06c17e4f43?w=800', 'info@bergenfjord.no', '+47 55-555-0100'),
-- Seoul - Modern luxury hotel
('Seoul Gangnam Luxury', 'Ultra-modern luxury hotel in trendy Gangnam district with cutting-edge amenities.', 'Teheran-ro 521', 'Seoul', 'South Korea', 5, 'https://images.unsplash.com/photo-1517154421773-0529f29ea451?w=800', 'info@seoulgangnarn.kr', '+82 2-555-0100'),

-- =====================================================
-- AFRICAN TOURIST DESTINATIONS
-- =====================================================
-- Kenya - Masai Mara Safari Lodge
('Masai Mara Safari Lodge', 'Authentic safari experience in the heart of Masai Mara with luxury tented camps and wildlife adventures.', 'Masai Mara National Reserve', 'Narok', 'Kenya', 5, 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800', 'info@masaimaralodge.co.ke', '+254 20-555-0100'),
-- Kenya - Nairobi Business Hotel
('Nairobi Safari Suites', 'Modern luxury hotel in Nairobi with rooftop views and easy access to national parks.', 'Kenyatta Avenue', 'Nairobi', 'Kenya', 4, 'https://images.unsplash.com/photo-1489392191049-fc10c97e64b6?w=800', 'info@nairobisafari.co.ke', '+254 20-555-0200'),
-- Kenya - Mombasa Beach Resort
('Diani Beach Paradise', 'Stunning beachfront resort on the white sands of Diani Beach with water sports and Swahili cuisine.', 'Diani Beach Road', 'Mombasa', 'Kenya', 5, 'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=800', 'info@dianiparadise.co.ke', '+254 40-555-0100'),

-- Tanzania - Serengeti Safari
('Serengeti Wildlife Lodge', 'Luxury safari lodge in the Serengeti with front-row seats to the Great Migration.', 'Serengeti National Park', 'Arusha', 'Tanzania', 5, 'https://images.unsplash.com/photo-1547471080-7cc2caa01a7e?w=800', 'info@serengetilodge.co.tz', '+255 27-555-0100'),
-- Tanzania - Zanzibar Beach
('Zanzibar Spice Island Resort', 'Exotic beach resort on Zanzibar Island with Stone Town heritage and pristine beaches.', 'Nungwi Beach', 'Zanzibar', 'Tanzania', 5, 'https://images.unsplash.com/photo-1586500036706-41963de24d8b?w=800', 'info@zanzibarspice.co.tz', '+255 24-555-0100'),
-- Tanzania - Kilimanjaro
('Kilimanjaro Mountain Lodge', 'Base camp lodge for Mount Kilimanjaro climbers with stunning mountain views.', 'Marangu Route', 'Moshi', 'Tanzania', 4, 'https://images.unsplash.com/photo-1609198092458-38a293c7ac4b?w=800', 'info@kikimanjarolodge.co.tz', '+255 27-555-0200'),

-- Rwanda - Gorilla Trekking
('Volcanoes Gorilla Lodge', 'Exclusive lodge for mountain gorilla trekking in the Virunga Mountains.', 'Volcanoes National Park', 'Musanze', 'Rwanda', 5, 'https://images.unsplash.com/photo-1580060839134-75a5edca2e99?w=800', 'info@volcanoesgorilla.rw', '+250 78-555-0100'),
-- Rwanda - Kigali City
('Kigali Serena Hotel', 'Premier city hotel in Rwanda capital with gardens and conference facilities.', 'KN 3 Avenue', 'Kigali', 'Rwanda', 5, 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800', 'info@kigaliserena.rw', '+250 78-555-0200'),

-- Uganda - Safari Lodge
('Bwindi Gorilla Sanctuary', 'Eco-lodge in Bwindi Impenetrable Forest for gorilla encounters and nature walks.', 'Bwindi Impenetrable National Park', 'Kabale', 'Uganda', 4, 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800', 'info@bwindigorilla.ug', '+256 41-555-0100'),
-- Uganda - Lake Victoria
('Lake Victoria Safari Resort', 'Lakeside resort on the shores of Lake Victoria with fishing and bird watching.', 'Entebbe Road', 'Entebbe', 'Uganda', 4, 'https://images.unsplash.com/photo-1559628233-100c798642d4?w=800', 'info@lakevictoria.ug', '+256 41-555-0200'),

-- Zambia - Victoria Falls
('Victoria Falls Safari Lodge', 'Luxury lodge near the majestic Victoria Falls with safari and adventure activities.', 'Mosi-oa-Tunya Road', 'Livingstone', 'Zambia', 5, 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800', 'info@vicfallslodge.zm', '+260 21-555-0100'),

-- Zimbabwe - Victoria Falls
('Victoria Falls Rainbow Hotel', 'Historic hotel with Victoria Falls views and rainforest spray experience.', 'Livingstone Way', 'Victoria Falls', 'Zimbabwe', 5, 'https://images.unsplash.com/photo-1504893524553-b855bce32c67?w=800', 'info@vicfallsrainbow.zw', '+263 83-555-0100'),

-- Botswana - Okavango Delta
('Okavango Delta Safari Camp', 'Premier safari camp in the Okavango Delta with mokoro excursions and wildlife viewing.', 'Okavango Delta', 'Maun', 'Botswana', 5, 'https://images.unsplash.com/photo-1547471080-7cc2caa01a7e?w=800', 'info@okavangodelta.bw', '+267 71-555-0100'),

-- Namibia - Desert Lodge
('Sossusvlei Desert Lodge', 'Luxury desert lodge near the iconic red dunes of Sossusvlei.', 'Namib Desert', 'Sossusvlei', 'Namibia', 5, 'https://images.unsplash.com/photo-1509316785289-025f5b846b35?w=800', 'info@sossusvlei.na', '+264 61-555-0100'),
-- Namibia - Etosha
('Etosha Safari Lodge', 'Safari lodge at Etosha National Park for incredible wildlife encounters.', 'Etosha National Park', 'Etosha', 'Namibia', 4, 'https://images.unsplash.com/photo-1516426122078-c23e76319801?w=800', 'info@etoshasafari.na', '+264 61-555-0200'),

-- Mauritius - Beach Resort
('Mauritius Blue Lagoon Resort', 'All-inclusive beach resort with turquoise lagoons and water sports.', 'Belle Mare Beach', 'Belle Mare', 'Mauritius', 5, 'https://images.unsplash.com/photo-1573843981267-be1999ff37cd?w=800', 'info@mauritiusblue.mu', '+230 555-0100'),

-- Madagascar - Rainforest Lodge
('Madagascar Lemur Lodge', 'Eco-lodge in Madagascar rainforest for lemur watching and biodiversity tours.', 'Andasibe National Park', 'Andasibe', 'Madagascar', 4, 'https://images.unsplash.com/photo-1580060839134-75a5edca2e99?w=800', 'info@lemurslodge.mg', '+261 20-555-0100'),

-- Ghana - Cape Coast
('Cape Coast Heritage Hotel', 'Historic hotel near Cape Coast Castle with cultural heritage experiences.', 'Castle Road', 'Cape Coast', 'Ghana', 4, 'https://images.unsplash.com/photo-1523805009345-7448845a9e53?w=800', 'info@capecoast.gh', '+233 33-555-0100'),

-- Senegal - Dakar Beach
('Dakar Atlantic Resort', 'Oceanfront resort in Dakar with African art, music, and Senegalese hospitality.', 'Corniche Ouest', 'Dakar', 'Senegal', 4, 'https://images.unsplash.com/photo-1540541338287-41700207dee6?w=800', 'info@dakaratlantic.sn', '+221 33-555-0100'),

-- =====================================================
-- SOUTH AMERICAN TOURIST DESTINATIONS
-- =====================================================
-- Peru - Machu Picchu
('Sacred Valley Lodge', 'Luxury lodge near Machu Picchu with Incan culture and mountain trekking.', 'Urubamba Valley', 'Cusco', 'Peru', 5, 'https://images.unsplash.com/photo-1526392060635-9d6019884377?w=800', 'info@sacredvalley.pe', '+51 84-555-0100'),

-- Colombia - Cartagena
('Cartagena Colonial Palace', 'Boutique hotel in Cartagena old town with colonial architecture and Caribbean vibes.', 'Ciudad Amurallada', 'Cartagena', 'Colombia', 5, 'https://images.unsplash.com/photo-1533106497176-45ae19e68ba2?w=800', 'info@cartagenapalace.co', '+57 5-555-0100'),

-- Argentina - Buenos Aires
('Buenos Aires Tango Hotel', 'Elegant hotel in Buenos Aires with tango shows and Argentine steakhouse.', 'Avenida 9 de Julio', 'Buenos Aires', 'Argentina', 5, 'https://images.unsplash.com/photo-1589909202802-8f4aadce1849?w=800', 'info@tangohotel.ar', '+54 11-555-0100'),
-- Argentina - Patagonia
('Patagonia Glacier Lodge', 'Adventure lodge near Perito Moreno Glacier in Patagonia wilderness.', 'Los Glaciares National Park', 'El Calafate', 'Argentina', 5, 'https://images.unsplash.com/photo-1502784444187-359ac186c5bb?w=800', 'info@patagonialodge.ar', '+54 2902-555-0100'),

-- Chile - Torres del Paine
('Torres del Paine Eco Lodge', 'Sustainable lodge in Torres del Paine with hiking and wildlife experiences.', 'Torres del Paine National Park', 'Puerto Natales', 'Chile', 5, 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=800', 'info@torreslodge.cl', '+56 61-555-0100'),

-- Costa Rica - Rainforest
('Arenal Volcano Retreat', 'Eco-resort near Arenal Volcano with hot springs and rainforest adventures.', 'La Fortuna', 'Alajuela', 'Costa Rica', 5, 'https://images.unsplash.com/photo-1580060839134-75a5edca2e99?w=800', 'info@arenalretreat.cr', '+506 2555-0100'),

-- =====================================================
-- ASIAN TOURIST DESTINATIONS
-- =====================================================
-- Vietnam - Halong Bay
('Halong Bay Cruise Resort', 'Floating resort in Halong Bay with limestone karst views and seafood cuisine.', 'Halong Bay', 'Quang Ninh', 'Vietnam', 5, 'https://images.unsplash.com/photo-1528127269322-539801943592?w=800', 'info@halongresort.vn', '+84 24-555-0100'),
-- Vietnam - Hoi An
('Hoi An Ancient Town Hotel', 'Boutique hotel in UNESCO Hoi An with lantern-lit streets and tailoring shops.', 'Ancient Town', 'Hoi An', 'Vietnam', 4, 'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=800', 'info@hoianancient.vn', '+84 235-555-0100'),

-- Cambodia - Angkor Wat
('Angkor Temple Suites', 'Luxury hotel near Angkor Wat with temple tours and Khmer cuisine.', 'Charles de Gaulle Boulevard', 'Siem Reap', 'Cambodia', 5, 'https://images.unsplash.com/photo-1600093463592-8e36ae95ef56?w=800', 'info@angkorsuites.kh', '+855 63-555-0100'),

-- Philippines - Palawan
('Palawan Island Paradise', 'Beach resort in Palawan with island hopping and underground river tours.', 'El Nido Beach', 'Palawan', 'Philippines', 5, 'https://images.unsplash.com/photo-1573843981267-be1999ff37cd?w=800', 'info@palawanparadise.ph', '+63 48-555-0100'),

-- Sri Lanka - Sigiriya
('Sigiriya Rock Fortress Hotel', 'Heritage hotel near Sigiriya Rock with ancient ruins and elephant safaris.', 'Sigiriya Road', 'Sigiriya', 'Sri Lanka', 4, 'https://images.unsplash.com/photo-1580060839134-75a5edca2e99?w=800', 'info@sigiriyahotel.lk', '+94 66-555-0100'),

-- Nepal - Kathmandu
('Kathmandu Heritage Palace', 'Traditional Nepali hotel with Himalayan views and Buddhist temple tours.', 'Thamel', 'Kathmandu', 'Nepal', 4, 'https://images.unsplash.com/photo-1544735716-392fe2489ffa?w=800', 'info@kathmandupalace.np', '+977 1-555-0100'),
-- Nepal - Everest Base Camp
('Everest View Lodge', 'Mountain lodge with Everest views for trekkers and mountaineers.', 'Namche Bazaar', 'Solukhumbu', 'Nepal', 4, 'https://images.unsplash.com/photo-1486911278844-a81c5267e227?w=800', 'info@everestview.np', '+977 38-555-0100'),

-- Bhutan - Paro
('Paro Valley Retreat', 'Luxury retreat in Bhutan with Tiger Nest monastery views and Buddhist traditions.', 'Paro Valley', 'Paro', 'Bhutan', 5, 'https://images.unsplash.com/photo-1566438480900-0609be27a4be?w=800', 'info@paroretreat.bt', '+975 8-555-0100'),

-- Laos - Luang Prabang
('Luang Prabang Heritage Hotel', 'French colonial hotel in UNESCO Luang Prabang with Mekong River views.', 'Sisavangvong Road', 'Luang Prabang', 'Laos', 4, 'https://images.unsplash.com/photo-1552733407-5d5c46c3bb3b?w=800', 'info@luangprabang.la', '+856 71-555-0100'),

-- Myanmar - Bagan
('Bagan Temples Resort', 'Resort overlooking ancient Bagan temples with hot air balloon experiences.', 'Old Bagan', 'Bagan', 'Myanmar', 5, 'https://images.unsplash.com/photo-1553913861-c0a422bcb318?w=800', 'info@bagantemples.mm', '+95 61-555-0100');

-- Insert room types for each hotel
INSERT INTO room_types (hotel_id, name, description, base_price, max_occupancy, image_url) VALUES 
-- Grand Palace Hotel Maldives (id: 1)
(1, 'Ocean View Suite', 'Luxurious suite with panoramic ocean views', 850.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(1, 'Overwater Villa', 'Private villa over crystal clear waters', 1500.00, 4, 'https://images.unsplash.com/photo-1439130490301-25e322d88054?w=800'),
(1, 'Beach Bungalow', 'Private bungalow steps from the beach', 650.00, 2, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
-- Santorini Blue Resort (id: 2)
(2, 'Caldera View Suite', 'Suite with stunning caldera views', 550.00, 2, 'https://images.unsplash.com/photo-1602002418082-a4443e081dd1?w=800'),
(2, 'Cave Suite', 'Traditional cave suite carved into rock', 450.00, 2, 'https://images.unsplash.com/photo-1615571022219-eb45cf7faa9d?w=800'),
(2, 'Honeymoon Villa', 'Romantic villa with private plunge pool', 750.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Ethiopian Heritage Lodge (id: 3)
(3, 'Mountain View Room', 'Comfortable room with mountain views', 180.00, 2, 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=800'),
(3, 'Heritage Suite', 'Spacious suite with traditional decor', 280.00, 4, 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=800'),
(3, 'Family Lodge', 'Large traditional lodge for families', 350.00, 6, 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800'),
-- Dubai Skyline Suites (id: 4)
(4, 'City View Suite', 'Modern suite with Dubai skyline views', 750.00, 2, 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800'),
(4, 'Burj Khalifa View Penthouse', 'Penthouse with Burj Khalifa views', 2500.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
(4, 'Executive Suite', 'Business-class suite with work area', 950.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
-- Paris Le Magnifique (id: 5)
(5, 'Classic Parisian Room', 'Elegant room with French decor', 450.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(5, 'Eiffel Tower Suite', 'Suite with Eiffel Tower views', 950.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(5, 'Romantic Suite', 'Luxurious suite for couples', 750.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Bali Tropical Paradise (id: 6)
(6, 'Garden Villa', 'Private villa with garden views', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(6, 'Rice Terrace Suite', 'Suite overlooking rice terraces', 420.00, 4, 'https://images.unsplash.com/photo-1605346434674-a440ca4dc4c0?w=800'),
(6, 'Pool Villa', 'Private villa with infinity pool', 580.00, 4, 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800'),
-- London Royal Crown (id: 7)
(7, 'Royal Suite', 'Elegant suite with royal decor', 680.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(7, 'Park View Room', 'Room overlooking Hyde Park', 520.00, 2, 'https://images.unsplash.com/photo-1595576508898-0ad5c879a061?w=800'),
(7, 'Classic British Room', 'Traditional British elegance', 450.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Tokyo Imperial Gardens (id: 8)
(8, 'Traditional Japanese Room', 'Tatami room with futon bedding', 380.00, 2, 'https://images.unsplash.com/photo-1522771739844-6a9f6d5f14af?w=800'),
(8, 'Imperial Suite', 'Luxurious suite with garden views', 750.00, 4, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(8, 'Modern Tokyo View', 'Contemporary room with city views', 480.00, 2, 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800'),
-- Sydney Harbor Vista (id: 9)
(9, 'Opera House View Suite', 'Suite with Sydney Opera House views', 620.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(9, 'Harbor Bridge Penthouse', 'Penthouse with harbor views', 1200.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
(9, 'Waterfront Room', 'Comfortable room with water views', 450.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
-- The Manhattan Grand (id: 10)
(10, 'Central Park View Suite', 'Suite overlooking Central Park', 850.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(10, 'Manhattan Penthouse', 'Luxury penthouse with skyline views', 2200.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
(10, 'Classic New York Room', 'Elegant room with city ambiance', 550.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Brooklyn Heights Boutique (id: 11)
(11, 'Skyline View Loft', 'Industrial loft with Manhattan views', 420.00, 2, 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800'),
(11, 'Brooklyn Suite', 'Trendy suite with local art', 580.00, 4, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(11, 'Urban Retreat Room', 'Cozy room with modern design', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
-- Venetian Palace Hotel (id: 12)
(12, 'Grand Canal Suite', 'Historic suite overlooking Grand Canal', 780.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(12, 'Palazzo Room', 'Elegant room with Venetian decor', 520.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(12, 'Royal Venetian Suite', 'Opulent suite with antique furnishings', 1100.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Ca Sagredo Grand (id: 13)
(13, 'Fresco Suite', 'Suite featuring original frescoes', 650.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(13, 'Canal View Room', 'Room with canal views', 480.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(13, 'Historic Palace Suite', 'Grand suite in 15th century wing', 950.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Table Mountain Lodge (id: 14)
(14, 'Mountain View Suite', 'Suite with Table Mountain views', 580.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(14, 'Safari Lodge Room', 'African-inspired lodge room', 420.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(14, 'Panorama Penthouse', 'Penthouse with 360° views', 1200.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- V&A Waterfront Suites (id: 15)
(15, 'Harbor View Suite', 'Suite overlooking the harbor', 450.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(15, 'Waterfront Deluxe', 'Deluxe room with waterfront access', 380.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(15, 'Marina Suite', 'Luxury suite with marina views', 650.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Riad Al Mamoun (id: 16)
(16, 'Courtyard Suite', 'Suite overlooking the courtyard', 380.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(16, 'Rooftop Terrace Room', 'Room with rooftop terrace access', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(16, 'Royal Moroccan Suite', 'Opulent suite with traditional tiles', 550.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- La Mamounia Palace (id: 17)
(17, 'Garden Suite', 'Suite overlooking palace gardens', 750.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(17, 'Atlas Mountain View', 'Room with mountain panorama', 580.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(17, 'Churchill Suite', 'Historic suite with legendary history', 1500.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Marina Bay Sands (id: 18)
(18, 'Infinity Pool Suite', 'Suite with infinity pool access', 950.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(18, 'Skypark View Room', 'Room with SkyPark views', 650.00, 2, 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800'),
(18, 'Presidential Suite', 'Ultimate luxury suite', 3500.00, 6, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Raffles Singapore (id: 19)
(19, 'Colonial Suite', 'Classic colonial-era suite', 680.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(19, 'Palm Court Room', 'Elegant room with courtyard views', 520.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(19, 'Presidential Suite', 'Historic presidential suite', 2200.00, 4, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
-- Copacabana Palace (id: 20)
(20, 'Ocean View Suite', 'Suite with Copacabana beach views', 720.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(20, 'Beachfront Room', 'Room steps from the beach', 480.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(20, 'Penthouse Suite', 'Penthouse with panoramic views', 1800.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Ipanema Beach Resort (id: 21)
(21, 'Beach View Room', 'Room with Ipanema beach views', 350.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(21, 'Two Brothers Suite', 'Suite with mountain views', 520.00, 4, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(21, 'Sunset Suite', 'Suite perfect for sunset watching', 680.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Zermatt Matterhorn Lodge (id: 22)
(22, 'Matterhorn View Suite', 'Suite with direct Matterhorn views', 780.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(22, 'Alpine Chalet Room', 'Cozy chalet-style room', 450.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(22, 'Ski-In Suite', 'Suite with ski-in access', 950.00, 4, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
-- St. Moritz Grand (id: 23)
(23, 'Lake View Suite', 'Suite overlooking the frozen lake', 850.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(23, 'Alpine Luxury Room', 'Premium room with mountain decor', 620.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(23, 'Royal Alpine Suite', 'Grand suite with fireplace', 1400.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Turks & Caicos Oasis (id: 24)
(24, 'Beachfront Villa', 'Private villa on Grace Bay', 980.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(24, 'Ocean Suite', 'Suite with turquoise water views', 650.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(24, 'Tropical Garden Room', 'Room surrounded by gardens', 420.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
-- Jamaica Blue Lagoon (id: 25)
(25, 'Overwater Bungalow', 'Bungalow over crystal waters', 750.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(25, 'Reggae Suite', 'Vibrant suite with island vibes', 520.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(25, 'Beach Cabana', 'Private cabana on the beach', 380.00, 2, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
-- Phuket Royal Villa (id: 26)
(26, 'Infinity Pool Villa', 'Villa with private infinity pool', 850.00, 4, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(26, 'Andaman Sea Suite', 'Suite overlooking Andaman Sea', 580.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(26, 'Thai Spa Villa', 'Villa with private spa facilities', 1100.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Bangkok Riverside Palace (id: 27)
(27, 'River View Suite', 'Suite overlooking Chao Phraya', 480.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(27, 'Thai Heritage Room', 'Room with traditional Thai decor', 350.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(27, 'Temple View Suite', 'Suite with temple views', 650.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Fiji Pearl Resort (id: 28)
(28, 'Island Bure', 'Traditional Fijian bure hut', 550.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(28, 'Beachfront Villa', 'Villa directly on the beach', 850.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(28, 'Coral Reef Suite', 'Suite near the coral reefs', 680.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
-- Reykjavik Northern Lights (id: 29)
(29, 'Aurora Suite', 'Glass-ceiling suite for aurora viewing', 580.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(29, 'Nordic Room', 'Minimalist Scandinavian room', 350.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(29, 'Glacier View Suite', 'Suite with glacier panorama', 750.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Vienna Imperial Palace (id: 30)
(30, 'Imperial Suite', 'Suite with Habsburg grandeur', 850.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(30, 'Concert Hall Room', 'Room near the concert halls', 520.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(30, 'Royal Apartment', 'Apartment with palace views', 1200.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Barcelona Gaudi Suites (id: 31)
(31, 'Gaudi Suite', 'Art Nouveau inspired suite', 480.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(31, 'Mediterranean Room', 'Room with sea views', 350.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(31, 'Rooftop Pool Suite', 'Suite with pool access', 680.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Ibiza Blue Heaven (id: 32)
(32, 'Beach Club Suite', 'Suite with beach club access', 650.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(32, 'Sunset View Room', 'Room perfect for sunset views', 450.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(32, 'Party Penthouse', 'Penthouse for the ultimate experience', 1500.00, 6, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Cancun Caribbean Dreams (id: 33)
(33, 'Caribbean Suite', 'Suite with turquoise water views', 550.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(33, 'Mayan Heritage Room', 'Room with Mayan-inspired decor', 380.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(33, 'All-Inclusive Villa', 'Private villa with all amenities', 980.00, 6, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Tulum Eco Resort (id: 34)
(34, 'Jungle Treehouse', 'Eco treehouse in the jungle', 420.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(34, 'Beach Eco Suite', 'Sustainable suite near beach', 350.00, 2, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
(34, 'Cenote View Villa', 'Villa overlooking a cenote', 680.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Maui Pacific Paradise (id: 35)
(35, 'Ocean View Suite', 'Suite with Pacific Ocean views', 720.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(35, 'Volcano View Room', 'Room with volcanic mountain views', 480.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(35, 'Hawaiian Villa', 'Traditional Hawaiian-style villa', 1100.00, 6, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Waikiki Beach Grand (id: 36)
(36, 'Diamond Head Suite', 'Suite with Diamond Head views', 680.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(36, 'Waikiki Beach Room', 'Room steps from Waikiki', 450.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(36, 'Aloha Penthouse', 'Penthouse with panoramic views', 1400.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Hong Kong Victoria Peak (id: 37)
(37, 'Peak View Suite', 'Suite at Victoria Peak', 850.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(37, 'Skyline Room', 'Room with Hong Kong skyline', 580.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(37, 'Harbor Penthouse', 'Penthouse overlooking harbor', 1800.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Kowloon Harbour Suites (id: 38)
(38, 'Symphony of Lights Suite', 'Suite for light show views', 520.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(38, 'Island View Room', 'Room overlooking Hong Kong Island', 380.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(38, 'Executive Suite', 'Business-class harbor suite', 720.00, 4, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
-- Taj Lake Palace (id: 39)
(39, 'Lake View Suite', 'Suite on Lake Pichola', 980.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(39, 'Royal Palace Room', 'Room with royal Rajasthani decor', 650.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(39, 'Maharaja Suite', 'Grand suite fit for royalty', 2500.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Mumbai Oberoi Grand (id: 40)
(40, 'Arabian Sea Suite', 'Suite overlooking Arabian Sea', 720.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(40, 'Marine Drive Room', 'Room on famous Marine Drive', 480.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(40, 'Gateway Penthouse', 'Penthouse with Gateway views', 1500.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Lisbon Alfama Palace (id: 41)
(41, 'Tagus River Suite', 'Suite with river views', 420.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(41, 'Fado Room', 'Room in historic Alfama', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(41, 'Palace Suite', 'Grand suite in the palace', 650.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Dubrovnik Old Town Suites (id: 42)
(42, 'Adriatic Sea Suite', 'Suite with Adriatic views', 580.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(42, 'Medieval Room', 'Room within ancient walls', 420.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(42, 'Kings Landing Suite', 'Grand suite with panoramic views', 850.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Cairo Pyramids View (id: 43)
(43, 'Pyramid View Suite', 'Suite facing the Great Pyramids', 750.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(43, 'Sphinx Room', 'Room with Sphinx views', 520.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(43, 'Pharaoh Suite', 'Luxurious Egyptian-themed suite', 1200.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Queenstown Alpine Resort (id: 44)
(44, 'Lake Wakatipu Suite', 'Suite overlooking the lake', 620.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(44, 'Adventure Room', 'Room for adventure seekers', 420.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(44, 'Remarkables View Villa', 'Villa with mountain views', 980.00, 6, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
-- Seychelles Paradise Islands (id: 45)
(45, 'Beach Villa', 'Private villa on pristine beach', 1100.00, 4, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(45, 'Granite Boulder Suite', 'Suite among iconic boulders', 850.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(45, 'Island Honeymoon Villa', 'Ultimate romantic getaway', 1500.00, 2, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Bergen Fjord Lodge (id: 46)
(46, 'Fjord View Suite', 'Suite overlooking the fjords', 480.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(46, 'Nordic Cabin', 'Traditional Norwegian cabin', 350.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(46, 'Aurora Chalet', 'Chalet for Northern Lights viewing', 680.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Seoul Gangnam Luxury (id: 47)
(47, 'K-Style Suite', 'Modern Korean-inspired suite', 520.00, 2, 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=800'),
(47, 'Gangnam View Room', 'Room with Gangnam district views', 380.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(47, 'Tech Executive Suite', 'High-tech luxury suite', 850.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),

-- =====================================================
-- AFRICAN TOURIST DESTINATION ROOM TYPES
-- =====================================================
-- Masai Mara Safari Lodge (id: 48)
(48, 'Safari Tent Suite', 'Luxury tented suite with savanna views', 650.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(48, 'Mara View Lodge', 'Lodge with Masai Mara panorama', 480.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(48, 'Wildlife Camp', 'Authentic safari camp experience', 750.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Nairobi Safari Suites (id: 49)
(49, 'City Safari Suite', 'Modern suite with city views', 380.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(49, 'Executive Room', 'Business-class room', 280.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(49, 'Penthouse Suite', 'Rooftop penthouse with views', 580.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Diani Beach Paradise (id: 50)
(50, 'Ocean View Suite', 'Suite overlooking Indian Ocean', 450.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(50, 'Beach Bungalow', 'Private bungalow on beach', 380.00, 2, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
(50, 'Family Villa', 'Spacious villa for families', 650.00, 6, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Serengeti Wildlife Lodge (id: 51)
(51, 'Migration View Suite', 'Suite with Great Migration views', 780.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(51, 'Bush Camp Tent', 'Authentic bush camp experience', 550.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(51, 'Serengeti Villa', 'Private villa in the wild', 950.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Zanzibar Spice Island Resort (id: 52)
(52, 'Spice Suite', 'Suite with Stone Town views', 480.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(52, 'Beach Villa', 'Beachfront private villa', 650.00, 4, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
(52, 'Traditional Zanzibari Room', 'Authentic Swahili decor', 320.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Kilimanjaro Mountain Lodge (id: 53)
(53, 'Mountain View Room', 'Room with Kilimanjaro views', 280.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(53, 'Climber Suite', 'Suite for mountaineers', 380.00, 4, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(53, 'Base Camp Lodge', 'Traditional mountain lodge', 250.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Volcanoes Gorilla Lodge (id: 54)
(54, 'Gorilla View Suite', 'Suite near gorilla habitat', 850.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(54, 'Mountain Forest Lodge', 'Lodge in volcanic forest', 650.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(54, 'Virunga Villa', 'Private villa with guides', 1100.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Kigali Serena Hotel (id: 55)
(55, 'Garden Suite', 'Suite overlooking gardens', 420.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(55, 'Executive Room', 'Modern business room', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(55, 'Presidential Suite', 'Luxury presidential suite', 780.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
-- Bwindi Gorilla Sanctuary (id: 56)
(56, 'Forest View Room', 'Room in impenetrable forest', 380.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(56, 'Gorilla Tracking Suite', 'Suite for gorilla trackers', 550.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(56, 'Eco Lodge', 'Sustainable forest lodge', 450.00, 4, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
-- Lake Victoria Safari Resort (id: 57)
(57, 'Lake View Suite', 'Suite overlooking Lake Victoria', 380.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(57, 'Fishing Lodge', 'Lodge for fishing enthusiasts', 280.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(57, 'Safari Room', 'Room with safari access', 320.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Victoria Falls Safari Lodge Zambia (id: 58)
(58, 'Falls View Suite', 'Suite with Victoria Falls views', 680.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(58, 'Bush Lodge', 'Traditional bush lodge', 480.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(58, 'Adventure Villa', 'Villa for adventure seekers', 850.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Victoria Falls Rainbow Hotel Zimbabwe (id: 59)
(59, 'Rainbow Suite', 'Suite with rainbow spray views', 620.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(59, 'Heritage Room', 'Room with historic charm', 420.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(59, 'Falls Penthouse', 'Penthouse with falls views', 950.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Okavango Delta Safari Camp (id: 60)
(60, 'Delta View Tent', 'Luxury tent with delta views', 750.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(60, 'Mokoro Suite', 'Suite with mokoro access', 580.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(60, 'Wildlife Villa', 'Private villa in wilderness', 980.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Sossusvlei Desert Lodge (id: 61)
(61, 'Dune View Suite', 'Suite with red dune views', 680.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(61, 'Desert Cabin', 'Traditional desert cabin', 450.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(61, 'Stargazing Villa', 'Villa with glass roof for stars', 850.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Etosha Safari Lodge (id: 62)
(62, 'Waterhole View Room', 'Room overlooking waterhole', 380.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(62, 'Safari Suite', 'Suite with game drive access', 480.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(62, 'Bush Camp', 'Authentic bush camping', 320.00, 2, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
-- Mauritius Blue Lagoon Resort (id: 63)
(63, 'Lagoon Suite', 'Suite overlooking lagoon', 580.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(63, 'Beach Villa', 'Private beachfront villa', 780.00, 4, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(63, 'Overwater Bungalow', 'Bungalow over crystal waters', 950.00, 2, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Madagascar Lemur Lodge (id: 64)
(64, 'Rainforest Room', 'Room in Madagascar rainforest', 280.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(64, 'Lemur Watch Suite', 'Suite for lemur photography', 380.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
(64, 'Eco Lodge', 'Sustainable eco lodge', 350.00, 4, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
-- Cape Coast Heritage Hotel (id: 65)
(65, 'Heritage Suite', 'Suite with historical views', 320.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(65, 'Castle View Room', 'Room overlooking castle', 250.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(65, 'Cultural Suite', 'Suite with African art', 420.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Dakar Atlantic Resort (id: 66)
(66, 'Ocean View Suite', 'Suite with Atlantic views', 380.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(66, 'Beach Room', 'Room on the beach', 280.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(66, 'African Art Suite', 'Suite with local art collection', 520.00, 4, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),

-- =====================================================
-- SOUTH AMERICAN ROOM TYPES
-- =====================================================
-- Sacred Valley Lodge Peru (id: 67)
(67, 'Inca View Suite', 'Suite with Sacred Valley views', 450.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(67, 'Mountain Room', 'Room in the Andes', 320.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(67, 'Machu Picchu Suite', 'Luxury suite near ruins', 650.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Cartagena Colonial Palace (id: 68)
(68, 'Colonial Suite', 'Suite with colonial decor', 480.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(68, 'Caribbean Room', 'Room with Caribbean views', 350.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(68, 'Rooftop Terrace Suite', 'Suite with rooftop pool', 680.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Buenos Aires Tango Hotel (id: 69)
(69, 'Tango Suite', 'Suite with tango show access', 420.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(69, 'City View Room', 'Room with Buenos Aires views', 320.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(69, 'Argentine Penthouse', 'Penthouse with steakhouse', 750.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Patagonia Glacier Lodge (id: 70)
(70, 'Glacier View Suite', 'Suite with glacier views', 580.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(70, 'Mountain Cabin', 'Cozy mountain cabin', 420.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(70, 'Adventure Lodge', 'Lodge for trekkers', 680.00, 4, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
-- Torres del Paine Eco Lodge (id: 71)
(71, 'Torres View Suite', 'Suite with Torres views', 650.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(71, 'Eco Dome', 'Sustainable geodesic dome', 480.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(71, 'Patagonia Villa', 'Private wilderness villa', 850.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Arenal Volcano Retreat (id: 72)
(72, 'Volcano View Suite', 'Suite with volcano views', 480.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(72, 'Hot Springs Room', 'Room with hot springs access', 380.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(72, 'Rainforest Villa', 'Villa in the jungle', 650.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),

-- =====================================================
-- ASIAN ROOM TYPES
-- =====================================================
-- Halong Bay Cruise Resort (id: 73)
(73, 'Karst View Suite', 'Suite with limestone views', 520.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(73, 'Cruise Cabin', 'Cabin on floating resort', 380.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(73, 'Presidential Suite', 'Luxury cruise suite', 780.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Hoi An Ancient Town Hotel (id: 74)
(74, 'Lantern Suite', 'Suite with lantern-lit views', 320.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(74, 'Heritage Room', 'Room with ancient town access', 250.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(74, 'Riverside Villa', 'Villa on the river', 480.00, 4, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
-- Angkor Temple Suites (id: 75)
(75, 'Temple View Suite', 'Suite with Angkor views', 450.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(75, 'Khmer Room', 'Room with Khmer decor', 320.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(75, 'Sunrise Suite', 'Suite for sunrise tours', 580.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Palawan Island Paradise (id: 76)
(76, 'Island View Suite', 'Suite with island views', 480.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(76, 'Beach Hut', 'Traditional beach hut', 320.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(76, 'Lagoon Villa', 'Private lagoon villa', 680.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Sigiriya Rock Fortress Hotel (id: 77)
(77, 'Rock View Suite', 'Suite with Sigiriya views', 380.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(77, 'Heritage Room', 'Room near ancient ruins', 280.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(77, 'Safari Suite', 'Suite with elephant safari', 520.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Kathmandu Heritage Palace (id: 78)
(78, 'Himalaya View Suite', 'Suite with mountain views', 320.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(78, 'Temple Room', 'Room near Buddhist temples', 250.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(78, 'Nepali Suite', 'Traditional Nepali decor', 420.00, 4, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800'),
-- Everest View Lodge (id: 79)
(79, 'Everest View Room', 'Room with Everest views', 280.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(79, 'Trekker Dorm', 'Shared dormitory for climbers', 120.00, 6, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(79, 'Summit Suite', 'Luxury suite at altitude', 450.00, 2, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Paro Valley Retreat (id: 80)
(80, 'Tiger Nest Suite', 'Suite with monastery views', 680.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(80, 'Valley Room', 'Room in Paro Valley', 450.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(80, 'Buddhist Retreat Villa', 'Private meditation villa', 950.00, 4, 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800'),
-- Luang Prabang Heritage Hotel (id: 81)
(81, 'Mekong View Suite', 'Suite with river views', 380.00, 2, 'https://images.unsplash.com/photo-1590490359683-658d3d23f972?w=800'),
(81, 'Colonial Room', 'French colonial style room', 280.00, 2, 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800'),
(81, 'Temple View Suite', 'Suite near morning alms', 480.00, 4, 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'),
-- Bagan Temples Resort (id: 82)
(82, 'Temple View Suite', 'Suite overlooking temples', 450.00, 2, 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800'),
(82, 'Balloon Suite', 'Suite with balloon access', 580.00, 2, 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800'),
(82, 'Ancient Villa', 'Private villa near temples', 720.00, 4, 'https://images.unsplash.com/photo-1571003123894-1f0594d2b5d9?w=800');

-- Insert rooms for each room type (5-8 rooms per hotel)
INSERT INTO rooms (hotel_id, room_type_id, room_number, floor, status) VALUES 
-- Grand Palace Hotel Maldives (1) - room_types 1,2,3
(1, 1, '101', 1, 'available'), (1, 1, '102', 1, 'available'), (1, 1, '103', 1, 'occupied'),
(1, 2, 'OW1', 1, 'available'), (1, 2, 'OW2', 1, 'available'), (1, 2, 'OW3', 1, 'maintenance'),
(1, 3, 'B1', 1, 'available'), (1, 3, 'B2', 1, 'available'),
-- Santorini Blue Resort (2) - room_types 4,5,6
(2, 4, '201', 2, 'available'), (2, 4, '202', 2, 'available'), (2, 4, '203', 2, 'occupied'),
(2, 5, 'CV1', 1, 'available'), (2, 5, 'CV2', 1, 'available'),
(2, 6, 'HM1', 1, 'available'), (2, 6, 'HM2', 1, 'available'),
-- Ethiopian Heritage Lodge (3) - room_types 7,8,9
(3, 7, '101', 1, 'available'), (3, 7, '102', 1, 'available'), (3, 7, '103', 1, 'available'),
(3, 8, '201', 2, 'available'), (3, 8, '202', 2, 'occupied'),
(3, 9, 'FL1', 1, 'available'),
-- Dubai Skyline Suites (4) - room_types 10,11,12
(4, 10, '501', 5, 'available'), (4, 10, '502', 5, 'available'), (4, 10, '503', 5, 'occupied'),
(4, 11, 'PH1', 50, 'available'), (4, 11, 'PH2', 51, 'available'),
(4, 12, '401', 4, 'available'), (4, 12, '402', 4, 'available'),
-- Paris Le Magnifique (5) - room_types 13,14,15
(5, 13, '101', 1, 'available'), (5, 13, '102', 1, 'occupied'), (5, 13, '103', 1, 'available'),
(5, 14, '501', 5, 'available'), (5, 14, '502', 5, 'available'),
(5, 15, '301', 3, 'available'), (5, 15, '302', 3, 'available'),
-- Bali Tropical Paradise (6) - room_types 16,17,18
(6, 16, 'GV1', 1, 'available'), (6, 16, 'GV2', 1, 'available'), (6, 16, 'GV3', 1, 'occupied'),
(6, 17, 'RT1', 1, 'available'), (6, 17, 'RT2', 1, 'available'),
(6, 18, 'PV1', 1, 'available'), (6, 18, 'PV2', 1, 'available'),
-- London Royal Crown (7) - room_types 19,20,21
(7, 19, '301', 3, 'available'), (7, 19, '302', 3, 'available'), (7, 19, '303', 3, 'occupied'),
(7, 20, '201', 2, 'available'), (7, 20, '202', 2, 'available'),
(7, 21, '101', 1, 'available'), (7, 21, '102', 1, 'available'),
-- Tokyo Imperial Gardens (8) - room_types 22,23,24
(8, 22, '101', 1, 'available'), (8, 22, '102', 1, 'available'), (8, 22, '103', 1, 'occupied'),
(8, 23, '501', 5, 'available'), (8, 23, '502', 5, 'available'),
(8, 24, '301', 3, 'available'), (8, 24, '302', 3, 'available'),
-- Sydney Harbor Vista (9) - room_types 25,26,27
(9, 25, '701', 7, 'available'), (9, 25, '702', 7, 'available'), (9, 25, '703', 7, 'occupied'),
(9, 26, 'PH1', 20, 'available'), (9, 26, 'PH2', 21, 'available'),
(9, 27, '501', 5, 'available'), (9, 27, '502', 5, 'available'),
-- The Manhattan Grand (10) - room_types 28,29,30
(10, 28, '1001', 10, 'available'), (10, 28, '1002', 10, 'available'), (10, 28, '1003', 10, 'occupied'),
(10, 29, 'PH1', 40, 'available'), (10, 29, 'PH2', 41, 'available'),
(10, 30, '801', 8, 'available'), (10, 30, '802', 8, 'available'),
-- Brooklyn Heights Boutique (11) - room_types 31,32,33
(11, 31, 'L1', 3, 'available'), (11, 31, 'L2', 3, 'available'), (11, 31, 'L3', 3, 'occupied'),
(11, 32, '201', 2, 'available'), (11, 32, '202', 2, 'available'),
(11, 33, '101', 1, 'available'), (11, 33, '102', 1, 'available'),
-- Venetian Palace Hotel (12) - room_types 34,35,36
(12, 34, 'GC1', 2, 'available'), (12, 34, 'GC2', 2, 'available'), (12, 34, 'GC3', 2, 'occupied'),
(12, 35, '101', 1, 'available'), (12, 35, '102', 1, 'available'),
(12, 36, 'RV1', 3, 'available'), (12, 36, 'RV2', 3, 'available'),
-- Ca Sagredo Grand (13) - room_types 37,38,39
(13, 37, 'F1', 2, 'available'), (13, 37, 'F2', 2, 'available'), (13, 37, 'F3', 2, 'occupied'),
(13, 38, '101', 1, 'available'), (13, 38, '102', 1, 'available'),
(13, 39, 'HP1', 3, 'available'), (13, 39, 'HP2', 3, 'available'),
-- Table Mountain Lodge (14) - room_types 40,41,42
(14, 40, 'MV1', 2, 'available'), (14, 40, 'MV2', 2, 'available'), (14, 40, 'MV3', 2, 'occupied'),
(14, 41, 'SL1', 1, 'available'), (14, 41, 'SL2', 1, 'available'),
(14, 42, 'PP1', 4, 'available'),
-- V&A Waterfront Suites (15) - room_types 43,44,45
(15, 43, '301', 3, 'available'), (15, 43, '302', 3, 'available'), (15, 43, '303', 3, 'occupied'),
(15, 44, '201', 2, 'available'), (15, 44, '202', 2, 'available'),
(15, 45, '401', 4, 'available'), (15, 45, '402', 4, 'available'),
-- Riad Al Mamoun (16) - room_types 46,47,48
(16, 46, 'CS1', 1, 'available'), (16, 46, 'CS2', 1, 'available'), (16, 46, 'CS3', 1, 'occupied'),
(16, 47, 'RT1', 2, 'available'), (16, 47, 'RT2', 2, 'available'),
(16, 48, 'RM1', 1, 'available'),
-- La Mamounia Palace (17) - room_types 49,50,51
(17, 49, 'GS1', 1, 'available'), (17, 49, 'GS2', 1, 'available'), (17, 49, 'GS3', 1, 'occupied'),
(17, 50, 'AM1', 2, 'available'), (17, 50, 'AM2', 2, 'available'),
(17, 51, 'CH1', 3, 'available'),
-- Marina Bay Sands (18) - room_types 52,53,54
(18, 52, '3501', 35, 'available'), (18, 52, '3502', 35, 'available'), (18, 52, '3503', 35, 'occupied'),
(18, 53, '2801', 28, 'available'), (18, 53, '2802', 28, 'available'),
(18, 54, 'PH1', 55, 'available'),
-- Raffles Singapore (19) - room_types 55,56,57
(19, 55, 'CS1', 2, 'available'), (19, 55, 'CS2', 2, 'available'), (19, 55, 'CS3', 2, 'occupied'),
(19, 56, 'PC1', 1, 'available'), (19, 56, 'PC2', 1, 'available'),
(19, 57, 'PS1', 3, 'available'),
-- Copacabana Palace (20) - room_types 58,59,60
(20, 58, '501', 5, 'available'), (20, 58, '502', 5, 'available'), (20, 58, '503', 5, 'occupied'),
(20, 59, '201', 2, 'available'), (20, 59, '202', 2, 'available'),
(20, 60, 'PH1', 10, 'available'),
-- Ipanema Beach Resort (21) - room_types 61,62,63
(21, 61, '301', 3, 'available'), (21, 61, '302', 3, 'available'), (21, 61, '303', 3, 'occupied'),
(21, 62, '401', 4, 'available'), (21, 62, '402', 4, 'available'),
(21, 63, '501', 5, 'available'), (21, 63, '502', 5, 'available'),
-- Zermatt Matterhorn Lodge (22) - room_types 64,65,66
(22, 64, 'MV1', 3, 'available'), (22, 64, 'MV2', 3, 'available'), (22, 64, 'MV3', 3, 'occupied'),
(22, 65, 'AC1', 2, 'available'), (22, 65, 'AC2', 2, 'available'),
(22, 66, 'SI1', 1, 'available'), (22, 66, 'SI2', 1, 'available'),
-- St. Moritz Grand (23) - room_types 67,68,69
(23, 67, 'LV1', 4, 'available'), (23, 67, 'LV2', 4, 'available'), (23, 67, 'LV3', 4, 'occupied'),
(23, 68, '301', 3, 'available'), (23, 68, '302', 3, 'available'),
(23, 69, 'RA1', 5, 'available'),
-- Turks & Caicos Oasis (24) - room_types 70,71,72
(24, 70, 'BV1', 1, 'available'), (24, 70, 'BV2', 1, 'available'), (24, 70, 'BV3', 1, 'occupied'),
(24, 71, 'OS1', 2, 'available'), (24, 71, 'OS2', 2, 'available'),
(24, 72, 'TG1', 1, 'available'), (24, 72, 'TG2', 1, 'available'),
-- Jamaica Blue Lagoon (25) - room_types 73,74,75
(25, 73, 'OB1', 1, 'available'), (25, 73, 'OB2', 1, 'available'), (25, 73, 'OB3', 1, 'occupied'),
(25, 74, 'RS1', 2, 'available'), (25, 74, 'RS2', 2, 'available'),
(25, 75, 'BC1', 1, 'available'), (25, 75, 'BC2', 1, 'available'),
-- Phuket Royal Villa (26) - room_types 76,77,78
(26, 76, 'IP1', 1, 'available'), (26, 76, 'IP2', 1, 'available'), (26, 76, 'IP3', 1, 'occupied'),
(26, 77, 'AS1', 2, 'available'), (26, 77, 'AS2', 2, 'available'),
(26, 78, 'TS1', 1, 'available'), (26, 78, 'TS2', 1, 'available'),
-- Bangkok Riverside Palace (27) - room_types 79,80,81
(27, 79, 'RV1', 5, 'available'), (27, 79, 'RV2', 5, 'available'), (27, 79, 'RV3', 5, 'occupied'),
(27, 80, '301', 3, 'available'), (27, 80, '302', 3, 'available'),
(27, 81, 'TV1', 6, 'available'), (27, 81, 'TV2', 6, 'available'),
-- Fiji Pearl Resort (28) - room_types 82,83,84
(28, 82, 'IB1', 1, 'available'), (28, 82, 'IB2', 1, 'available'), (28, 82, 'IB3', 1, 'occupied'),
(28, 83, 'BF1', 1, 'available'), (28, 83, 'BF2', 1, 'available'),
(28, 84, 'CR1', 1, 'available'), (28, 84, 'CR2', 1, 'available'),
-- Reykjavik Northern Lights (29) - room_types 85,86,87
(29, 85, 'AU1', 3, 'available'), (29, 85, 'AU2', 3, 'available'), (29, 85, 'AU3', 3, 'occupied'),
(29, 86, '201', 2, 'available'), (29, 86, '202', 2, 'available'),
(29, 87, 'GV1', 4, 'available'),
-- Vienna Imperial Palace (30) - room_types 88,89,90
(30, 88, 'IS1', 3, 'available'), (30, 88, 'IS2', 3, 'available'), (30, 88, 'IS3', 3, 'occupied'),
(30, 89, '201', 2, 'available'), (30, 89, '202', 2, 'available'),
(30, 90, 'RA1', 4, 'available'),
-- Barcelona Gaudi Suites (31) - room_types 91,92,93
(31, 91, 'GS1', 3, 'available'), (31, 91, 'GS2', 3, 'available'), (31, 91, 'GS3', 3, 'occupied'),
(31, 92, '201', 2, 'available'), (31, 92, '202', 2, 'available'),
(31, 93, 'RP1', 5, 'available'), (31, 93, 'RP2', 5, 'available'),
-- Ibiza Blue Heaven (32) - room_types 94,95,96
(32, 94, 'BC1', 2, 'available'), (32, 94, 'BC2', 2, 'available'), (32, 94, 'BC3', 2, 'occupied'),
(32, 95, '301', 3, 'available'), (32, 95, '302', 3, 'available'),
(32, 96, 'PP1', 5, 'available'),
-- Cancun Caribbean Dreams (33) - room_types 97,98,99
(33, 97, 'CS1', 4, 'available'), (33, 97, 'CS2', 4, 'available'), (33, 97, 'CS3', 4, 'occupied'),
(33, 98, '301', 3, 'available'), (33, 98, '302', 3, 'available'),
(33, 99, 'AV1', 1, 'available'), (33, 99, 'AV2', 1, 'available'),
-- Tulum Eco Resort (34) - room_types 100,101,102
(34, 100, 'JT1', 2, 'available'), (34, 100, 'JT2', 2, 'available'), (34, 100, 'JT3', 2, 'occupied'),
(34, 101, 'BE1', 1, 'available'), (34, 101, 'BE2', 1, 'available'),
(34, 102, 'CV1', 1, 'available'),
-- Maui Pacific Paradise (35) - room_types 103,104,105
(35, 103, 'OV1', 5, 'available'), (35, 103, 'OV2', 5, 'available'), (35, 103, 'OV3', 5, 'occupied'),
(35, 104, '301', 3, 'available'), (35, 104, '302', 3, 'available'),
(35, 105, 'HV1', 1, 'available'),
-- Waikiki Beach Grand (36) - room_types 106,107,108
(36, 106, 'DH1', 8, 'available'), (36, 106, 'DH2', 8, 'available'), (36, 106, 'DH3', 8, 'occupied'),
(36, 107, '501', 5, 'available'), (36, 107, '502', 5, 'available'),
(36, 108, 'AP1', 15, 'available'),
-- Hong Kong Victoria Peak (37) - room_types 109,110,111
(37, 109, 'PV1', 10, 'available'), (37, 109, 'PV2', 10, 'available'), (37, 109, 'PV3', 10, 'occupied'),
(37, 110, '801', 8, 'available'), (37, 110, '802', 8, 'available'),
(37, 111, 'HP1', 15, 'available'),
-- Kowloon Harbour Suites (38) - room_types 112,113,114
(38, 112, 'SL1', 12, 'available'), (38, 112, 'SL2', 12, 'available'), (38, 112, 'SL3', 12, 'occupied'),
(38, 113, '601', 6, 'available'), (38, 113, '602', 6, 'available'),
(38, 114, 'ES1', 10, 'available'), (38, 114, 'ES2', 10, 'available'),
-- Taj Lake Palace (39) - room_types 115,116,117
(39, 115, 'LV1', 2, 'available'), (39, 115, 'LV2', 2, 'available'), (39, 115, 'LV3', 2, 'occupied'),
(39, 116, 'RP1', 1, 'available'), (39, 116, 'RP2', 1, 'available'),
(39, 117, 'MS1', 3, 'available'),
-- Mumbai Oberoi Grand (40) - room_types 118,119,120
(40, 118, 'AS1', 10, 'available'), (40, 118, 'AS2', 10, 'available'), (40, 118, 'AS3', 10, 'occupied'),
(40, 119, '501', 5, 'available'), (40, 119, '502', 5, 'available'),
(40, 120, 'GP1', 15, 'available'),
-- Lisbon Alfama Palace (41) - room_types 121,122,123
(41, 121, 'TR1', 3, 'available'), (41, 121, 'TR2', 3, 'available'), (41, 121, 'TR3', 3, 'occupied'),
(41, 122, '201', 2, 'available'), (41, 122, '202', 2, 'available'),
(41, 123, 'PS1', 4, 'available'),
-- Dubrovnik Old Town Suites (42) - room_types 124,125,126
(42, 124, 'AS1', 3, 'available'), (42, 124, 'AS2', 3, 'available'), (42, 124, 'AS3', 3, 'occupied'),
(42, 125, '201', 2, 'available'), (42, 125, '202', 2, 'available'),
(42, 126, 'KL1', 4, 'available'),
-- Cairo Pyramids View (43) - room_types 127,128,129
(43, 127, 'PV1', 5, 'available'), (43, 127, 'PV2', 5, 'available'), (43, 127, 'PV3', 5, 'occupied'),
(43, 128, '301', 3, 'available'), (43, 128, '302', 3, 'available'),
(43, 129, 'PH1', 6, 'available'),
-- Queenstown Alpine Resort (44) - room_types 130,131,132
(44, 130, 'LW1', 4, 'available'), (44, 130, 'LW2', 4, 'available'), (44, 130, 'LW3', 4, 'occupied'),
(44, 131, '201', 2, 'available'), (44, 131, '202', 2, 'available'),
(44, 132, 'RV1', 5, 'available'),
-- Seychelles Paradise Islands (45) - room_types 133,134,135
(45, 133, 'BV1', 1, 'available'), (45, 133, 'BV2', 1, 'available'), (45, 133, 'BV3', 1, 'occupied'),
(45, 134, 'GB1', 1, 'available'), (45, 134, 'GB2', 1, 'available'),
(45, 135, 'IH1', 1, 'available'),
-- Bergen Fjord Lodge (46) - room_types 136,137,138
(46, 136, 'FV1', 3, 'available'), (46, 136, 'FV2', 3, 'available'), (46, 136, 'FV3', 3, 'occupied'),
(46, 137, 'NC1', 1, 'available'), (46, 137, 'NC2', 1, 'available'),
(46, 138, 'AC1', 2, 'available'),
-- Seoul Gangnam Luxury (47) - room_types 139,140,141
(47, 139, 'KS1', 15, 'available'), (47, 139, 'KS2', 15, 'available'), (47, 139, 'KS3', 15, 'occupied'),
(47, 140, '1001', 10, 'available'), (47, 140, '1002', 10, 'available'),
(47, 141, 'TE1', 20, 'available'),

-- =====================================================
-- AFRICAN TOURIST DESTINATION ROOMS
-- =====================================================
-- Masai Mara Safari Lodge (48) - room_types 142,143,144
(48, 142, 'ST1', 1, 'available'), (48, 142, 'ST2', 1, 'available'), (48, 142, 'ST3', 1, 'occupied'),
(48, 143, 'MV1', 1, 'available'), (48, 143, 'MV2', 1, 'available'),
(48, 144, 'WC1', 1, 'available'),
-- Nairobi Safari Suites (49) - room_types 145,146,147
(49, 145, '301', 3, 'available'), (49, 145, '302', 3, 'available'), (49, 145, '303', 3, 'occupied'),
(49, 146, '201', 2, 'available'), (49, 146, '202', 2, 'available'),
(49, 147, 'PH1', 10, 'available'),
-- Diani Beach Paradise (50) - room_types 148,149,150
(50, 148, 'OV1', 1, 'available'), (50, 148, 'OV2', 1, 'available'), (50, 148, 'OV3', 1, 'occupied'),
(50, 149, 'BB1', 1, 'available'), (50, 149, 'BB2', 1, 'available'),
(50, 150, 'FV1', 1, 'available'),
-- Serengeti Wildlife Lodge (51) - room_types 151,152,153
(51, 151, 'MG1', 1, 'available'), (51, 151, 'MG2', 1, 'available'), (51, 151, 'MG3', 1, 'occupied'),
(51, 152, 'BC1', 1, 'available'), (51, 152, 'BC2', 1, 'available'),
(51, 153, 'SV1', 1, 'available'),
-- Zanzibar Spice Island Resort (52) - room_types 154,155,156
(52, 154, 'SS1', 2, 'available'), (52, 154, 'SS2', 2, 'available'), (52, 154, 'SS3', 2, 'occupied'),
(52, 155, 'BV1', 1, 'available'), (52, 155, 'BV2', 1, 'available'),
(52, 156, 'TZ1', 1, 'available'),
-- Kilimanjaro Mountain Lodge (53) - room_types 157,158,159
(53, 157, 'MV1', 1, 'available'), (53, 157, 'MV2', 1, 'available'), (53, 157, 'MV3', 1, 'occupied'),
(53, 158, 'CS1', 2, 'available'), (53, 158, 'CS2', 2, 'available'),
(53, 159, 'BC1', 1, 'available'),
-- Volcanoes Gorilla Lodge (54) - room_types 160,161,162
(54, 160, 'GV1', 1, 'available'), (54, 160, 'GV2', 1, 'available'), (54, 160, 'GV3', 1, 'occupied'),
(54, 161, 'MF1', 1, 'available'), (54, 161, 'MF2', 1, 'available'),
(54, 162, 'VV1', 1, 'available'),
-- Kigali Serena Hotel (55) - room_types 163,164,165
(55, 163, 'GS1', 2, 'available'), (55, 163, 'GS2', 2, 'available'), (55, 163, 'GS3', 2, 'occupied'),
(55, 164, '301', 3, 'available'), (55, 164, '302', 3, 'available'),
(55, 165, 'PS1', 5, 'available'),
-- Bwindi Gorilla Sanctuary (56) - room_types 166,167,168
(56, 166, 'FV1', 1, 'available'), (56, 166, 'FV2', 1, 'available'), (56, 166, 'FV3', 1, 'occupied'),
(56, 167, 'GT1', 1, 'available'), (56, 167, 'GT2', 1, 'available'),
(56, 168, 'EL1', 1, 'available'),
-- Lake Victoria Safari Resort (57) - room_types 169,170,171
(57, 169, 'LV1', 2, 'available'), (57, 169, 'LV2', 2, 'available'), (57, 169, 'LV3', 2, 'occupied'),
(57, 170, 'FL1', 1, 'available'), (57, 170, 'FL2', 1, 'available'),
(57, 171, 'SR1', 1, 'available'),
-- Victoria Falls Safari Lodge Zambia (58) - room_types 172,173,174
(58, 172, 'FV1', 2, 'available'), (58, 172, 'FV2', 2, 'available'), (58, 172, 'FV3', 2, 'occupied'),
(58, 173, 'BL1', 1, 'available'), (58, 173, 'BL2', 1, 'available'),
(58, 174, 'AV1', 1, 'available'),
-- Victoria Falls Rainbow Hotel Zimbabwe (59) - room_types 175,176,177
(59, 175, 'RS1', 3, 'available'), (59, 175, 'RS2', 3, 'available'), (59, 175, 'RS3', 3, 'occupied'),
(59, 176, 'HR1', 2, 'available'), (59, 176, 'HR2', 2, 'available'),
(59, 177, 'FP1', 5, 'available'),
-- Okavango Delta Safari Camp (60) - room_types 178,179,180
(60, 178, 'DV1', 1, 'available'), (60, 178, 'DV2', 1, 'available'), (60, 178, 'DV3', 1, 'occupied'),
(60, 179, 'MS1', 1, 'available'), (60, 179, 'MS2', 1, 'available'),
(60, 180, 'WV1', 1, 'available'),
-- Sossusvlei Desert Lodge (61) - room_types 181,182,183
(61, 181, 'DV1', 1, 'available'), (61, 181, 'DV2', 1, 'available'), (61, 181, 'DV3', 1, 'occupied'),
(61, 182, 'DC1', 1, 'available'), (61, 182, 'DC2', 1, 'available'),
(61, 183, 'SG1', 1, 'available'),
-- Etosha Safari Lodge (62) - room_types 184,185,186
(62, 184, 'WH1', 1, 'available'), (62, 184, 'WH2', 1, 'available'), (62, 184, 'WH3', 1, 'occupied'),
(62, 185, 'SS1', 1, 'available'), (62, 185, 'SS2', 1, 'available'),
(62, 186, 'BC1', 1, 'available'),
-- Mauritius Blue Lagoon Resort (63) - room_types 187,188,189
(63, 187, 'LS1', 2, 'available'), (63, 187, 'LS2', 2, 'available'), (63, 187, 'LS3', 2, 'occupied'),
(63, 188, 'BV1', 1, 'available'), (63, 188, 'BV2', 1, 'available'),
(63, 189, 'OB1', 1, 'available'),
-- Madagascar Lemur Lodge (64) - room_types 190,191,192
(64, 190, 'RF1', 1, 'available'), (64, 190, 'RF2', 1, 'available'), (64, 190, 'RF3', 1, 'occupied'),
(64, 191, 'LW1', 1, 'available'), (64, 191, 'LW2', 1, 'available'),
(64, 192, 'EL1', 1, 'available'),
-- Cape Coast Heritage Hotel (65) - room_types 193,194,195
(65, 193, 'HS1', 2, 'available'), (65, 193, 'HS2', 2, 'available'), (65, 193, 'HS3', 2, 'occupied'),
(65, 194, 'CV1', 1, 'available'), (65, 194, 'CV2', 1, 'available'),
(65, 195, 'CS1', 2, 'available'),
-- Dakar Atlantic Resort (66) - room_types 196,197,198
(66, 196, 'OV1', 3, 'available'), (66, 196, 'OV2', 3, 'available'), (66, 196, 'OV3', 3, 'occupied'),
(66, 197, 'BR1', 1, 'available'), (66, 197, 'BR2', 1, 'available'),
(66, 198, 'AA1', 2, 'available'),

-- =====================================================
-- SOUTH AMERICAN ROOMS
-- =====================================================
-- Sacred Valley Lodge Peru (67) - room_types 199,200,201
(67, 199, 'IV1', 2, 'available'), (67, 199, 'IV2', 2, 'available'), (67, 199, 'IV3', 2, 'occupied'),
(67, 200, 'MR1', 1, 'available'), (67, 200, 'MR2', 1, 'available'),
(67, 201, 'MP1', 3, 'available'),
-- Cartagena Colonial Palace (68) - room_types 202,203,204
(68, 202, 'CS1', 2, 'available'), (68, 202, 'CS2', 2, 'available'), (68, 202, 'CS3', 2, 'occupied'),
(68, 203, 'CR1', 1, 'available'), (68, 203, 'CR2', 1, 'available'),
(68, 204, 'RT1', 3, 'available'),
-- Buenos Aires Tango Hotel (69) - room_types 205,206,207
(69, 205, 'TS1', 4, 'available'), (69, 205, 'TS2', 4, 'available'), (69, 205, 'TS3', 4, 'occupied'),
(69, 206, 'CV1', 2, 'available'), (69, 206, 'CV2', 2, 'available'),
(69, 207, 'AP1', 8, 'available'),
-- Patagonia Glacier Lodge (70) - room_types 208,209,210
(70, 208, 'GV1', 2, 'available'), (70, 208, 'GV2', 2, 'available'), (70, 208, 'GV3', 2, 'occupied'),
(70, 209, 'MC1', 1, 'available'), (70, 209, 'MC2', 1, 'available'),
(70, 210, 'AL1', 1, 'available'),
-- Torres del Paine Eco Lodge (71) - room_types 211,212,213
(71, 211, 'TV1', 2, 'available'), (71, 211, 'TV2', 2, 'available'), (71, 211, 'TV3', 2, 'occupied'),
(71, 212, 'ED1', 1, 'available'), (71, 212, 'ED2', 1, 'available'),
(71, 213, 'PV1', 1, 'available'),
-- Arenal Volcano Retreat (72) - room_types 214,215,216
(72, 214, 'VV1', 2, 'available'), (72, 214, 'VV2', 2, 'available'), (72, 214, 'VV3', 2, 'occupied'),
(72, 215, 'HS1', 1, 'available'), (72, 215, 'HS2', 1, 'available'),
(72, 216, 'RV1', 1, 'available'),

-- =====================================================
-- ASIAN ROOMS
-- =====================================================
-- Halong Bay Cruise Resort (73) - room_types 217,218,219
(73, 217, 'KV1', 1, 'available'), (73, 217, 'KV2', 1, 'available'), (73, 217, 'KV3', 1, 'occupied'),
(73, 218, 'CC1', 1, 'available'), (73, 218, 'CC2', 1, 'available'),
(73, 219, 'PS1', 2, 'available'),
-- Hoi An Ancient Town Hotel (74) - room_types 220,221,222
(74, 220, 'LS1', 2, 'available'), (74, 220, 'LS2', 2, 'available'), (74, 220, 'LS3', 2, 'occupied'),
(74, 221, 'HR1', 1, 'available'), (74, 221, 'HR2', 1, 'available'),
(74, 222, 'RV1', 1, 'available'),
-- Angkor Temple Suites (75) - room_types 223,224,225
(75, 223, 'TV1', 2, 'available'), (75, 223, 'TV2', 2, 'available'), (75, 223, 'TV3', 2, 'occupied'),
(75, 224, 'KR1', 1, 'available'), (75, 224, 'KR2', 1, 'available'),
(75, 225, 'SS1', 3, 'available'),
-- Palawan Island Paradise (76) - room_types 226,227,228
(76, 226, 'IV1', 2, 'available'), (76, 226, 'IV2', 2, 'available'), (76, 226, 'IV3', 2, 'occupied'),
(76, 227, 'BH1', 1, 'available'), (76, 227, 'BH2', 1, 'available'),
(76, 228, 'LV1', 1, 'available'),
-- Sigiriya Rock Fortress Hotel (77) - room_types 229,230,231
(77, 229, 'RV1', 2, 'available'), (77, 229, 'RV2', 2, 'available'), (77, 229, 'RV3', 2, 'occupied'),
(77, 230, 'HR1', 1, 'available'), (77, 230, 'HR2', 1, 'available'),
(77, 231, 'SS1', 1, 'available'),
-- Kathmandu Heritage Palace (78) - room_types 232,233,234
(78, 232, 'HV1', 2, 'available'), (78, 232, 'HV2', 2, 'available'), (78, 232, 'HV3', 2, 'occupied'),
(78, 233, 'TR1', 1, 'available'), (78, 233, 'TR2', 1, 'available'),
(78, 234, 'NS1', 1, 'available'),
-- Everest View Lodge (79) - room_types 235,236,237
(79, 235, 'EV1', 1, 'available'), (79, 235, 'EV2', 1, 'available'), (79, 235, 'EV3', 1, 'occupied'),
(79, 236, 'TD1', 1, 'available'), (79, 236, 'TD2', 1, 'available'),
(79, 237, 'SS1', 1, 'available'),
-- Paro Valley Retreat (80) - room_types 238,239,240
(80, 238, 'TN1', 2, 'available'), (80, 238, 'TN2', 2, 'available'), (80, 238, 'TN3', 2, 'occupied'),
(80, 239, 'VR1', 1, 'available'), (80, 239, 'VR2', 1, 'available'),
(80, 240, 'BR1', 1, 'available'),
-- Luang Prabang Heritage Hotel (81) - room_types 241,242,243
(81, 241, 'MV1', 2, 'available'), (81, 241, 'MV2', 2, 'available'), (81, 241, 'MV3', 2, 'occupied'),
(81, 242, 'CR1', 1, 'available'), (81, 242, 'CR2', 1, 'available'),
(81, 243, 'TV1', 2, 'available'),
-- Bagan Temples Resort (82) - room_types 244,245,246
(82, 244, 'TV1', 2, 'available'), (82, 244, 'TV2', 2, 'available'), (82, 244, 'TV3', 2, 'occupied'),
(82, 245, 'BS1', 1, 'available'), (82, 245, 'BS2', 1, 'available'),
(82, 246, 'AV1', 1, 'available');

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
(9, 1), (9, 2), (9, 4), (9, 5), (9, 6), (9, 7), (9, 8), (9, 10);

-- Insert a sample customer
INSERT INTO users (email, password, role, first_name, last_name, phone) VALUES 
('customer@test.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'customer', 'John', 'Doe', '+1-555-123-4567');

-- Insert sample bookings
INSERT INTO bookings (user_id, hotel_id, room_id, check_in, check_out, guests, total_price, status) VALUES 
(2, 1, 3, '2025-12-25', '2025-12-30', 2, 4250.00, 'confirmed'),
(2, 2, 11, '2025-01-15', '2025-01-20', 2, 2250.00, 'pending');
