<?php
/**
 * Hotel Model Class
 * Tourism Management System - Hotel Management (Group 6)
 */

require_once __DIR__ . '/Database.php';

class Hotel {
    private $db;
    private $table = 'hotels';

    public function __construct() {
        $this->db = Database::getInstance();
    }

    /**
     * Create a new hotel
     * @param array $data Hotel data
     * @return int Hotel ID
     */
    public function create($data) {
        $sql = "INSERT INTO {$this->table} (name, description, address, city, country, star_rating, image_url, contact_email, contact_phone, status) 
                VALUES (:name, :description, :address, :city, :country, :star_rating, :image_url, :contact_email, :contact_phone, :status)";
        
        $params = [
            ':name' => $data['name'],
            ':description' => $data['description'] ?? '',
            ':address' => $data['address'] ?? '',
            ':city' => $data['city'] ?? '',
            ':country' => $data['country'] ?? '',
            ':star_rating' => $data['star_rating'] ?? 3,
            ':image_url' => $data['image_url'] ?? '',
            ':contact_email' => $data['contact_email'] ?? '',
            ':contact_phone' => $data['contact_phone'] ?? '',
            ':status' => $data['status'] ?? 'active'
        ];

        $this->db->query($sql, $params);
        return $this->db->lastInsertId();
    }

    /**
     * Get hotel by ID
     * @param int $id Hotel ID
     * @return array|false
     */
    public function getById($id) {
        $sql = "SELECT h.*, 
                    (SELECT COUNT(*) FROM rooms r WHERE r.hotel_id = h.id) as total_rooms,
                    (SELECT COUNT(*) FROM rooms r WHERE r.hotel_id = h.id AND r.status = 'available') as available_rooms
                FROM {$this->table} h WHERE h.id = :id";
        $stmt = $this->db->query($sql, [':id' => $id]);
        $hotel = $stmt->fetch();

        if ($hotel) {
            $hotel['amenities'] = $this->getAmenities($id);
            $hotel['room_types'] = $this->getRoomTypes($id);
        }

        return $hotel;
    }

    /**
     * Get all hotels
     * @param array $filters Optional filters
     * @return array
     */
    public function getAll($filters = []) {
        $sql = "SELECT h.*, 
                    (SELECT COUNT(*) FROM rooms r WHERE r.hotel_id = h.id) as total_rooms,
                    (SELECT COUNT(*) FROM rooms r WHERE r.hotel_id = h.id AND r.status = 'available') as available_rooms,
                    (SELECT MIN(rt.base_price) FROM room_types rt WHERE rt.hotel_id = h.id) as min_price
                FROM {$this->table} h WHERE 1=1";
        $params = [];

        if (!empty($filters['city'])) {
            $sql .= " AND h.city LIKE :city";
            $params[':city'] = '%' . $filters['city'] . '%';
        }

        if (!empty($filters['country'])) {
            $sql .= " AND h.country LIKE :country";
            $params[':country'] = '%' . $filters['country'] . '%';
        }

        if (!empty($filters['star_rating'])) {
            $sql .= " AND h.star_rating >= :star_rating";
            $params[':star_rating'] = $filters['star_rating'];
        }

        if (!empty($filters['status'])) {
            $sql .= " AND h.status = :status";
            $params[':status'] = $filters['status'];
        }

        if (!empty($filters['search'])) {
            $sql .= " AND (h.name LIKE :search OR h.city LIKE :search2 OR h.country LIKE :search3)";
            $params[':search'] = '%' . $filters['search'] . '%';
            $params[':search2'] = '%' . $filters['search'] . '%';
            $params[':search3'] = '%' . $filters['search'] . '%';
        }

        $sql .= " ORDER BY h.star_rating DESC, h.name ASC";

        if (!empty($filters['limit'])) {
            $sql .= " LIMIT " . (int)$filters['limit'];
            if (!empty($filters['offset'])) {
                $sql .= " OFFSET " . (int)$filters['offset'];
            }
        }

        $stmt = $this->db->query($sql, $params);
        $hotels = $stmt->fetchAll();

        // Get amenities and room_types for each hotel
        foreach ($hotels as &$hotel) {
            $hotel['amenities'] = $this->getAmenities($hotel['id']);
            $hotel['room_types'] = $this->getRoomTypes($hotel['id']);
            
            // Add simplified fields for external API consumers
            // Price: alias for min_price (for compatibility with other groups)
            $hotel['price'] = $hotel['min_price'] ?? 0;
            
            // Amenity names: simple string array for easy display
            $hotel['amenity_names'] = array_map(function($a) { 
                return $a['name']; 
            }, $hotel['amenities']);
        }

        return $hotels;
    }

    /**
     * Update hotel
     * @param int $id Hotel ID
     * @param array $data Hotel data
     * @return bool
     */
    public function update($id, $data) {
        $fields = [];
        $params = [':id' => $id];

        $allowedFields = ['name', 'description', 'address', 'city', 'country', 'star_rating', 'image_url', 'contact_email', 'contact_phone', 'status'];
        
        foreach ($allowedFields as $field) {
            if (isset($data[$field])) {
                $fields[] = "{$field} = :{$field}";
                $params[":{$field}"] = $data[$field];
            }
        }

        if (empty($fields)) {
            return false;
        }

        $sql = "UPDATE {$this->table} SET " . implode(', ', $fields) . " WHERE id = :id";
        $this->db->query($sql, $params);
        return true;
    }

    /**
     * Delete hotel
     * @param int $id Hotel ID
     * @return bool
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id = :id";
        $this->db->query($sql, [':id' => $id]);
        return true;
    }

    /**
     * Get hotel amenities
     * @param int $hotelId Hotel ID
     * @return array
     */
    public function getAmenities($hotelId) {
        $sql = "SELECT a.* FROM amenities a 
                INNER JOIN hotel_amenities ha ON a.id = ha.amenity_id 
                WHERE ha.hotel_id = :hotel_id";
        $stmt = $this->db->query($sql, [':hotel_id' => $hotelId]);
        return $stmt->fetchAll();
    }

    /**
     * Get room types for hotel
     * @param int $hotelId Hotel ID
     * @return array
     */
    public function getRoomTypes($hotelId) {
        $sql = "SELECT rt.*, 
                    (SELECT COUNT(*) FROM rooms r WHERE r.room_type_id = rt.id AND r.status = 'available') as available_count
                FROM room_types rt WHERE rt.hotel_id = :hotel_id";
        $stmt = $this->db->query($sql, [':hotel_id' => $hotelId]);
        return $stmt->fetchAll();
    }

    /**
     * Add amenity to hotel
     * @param int $hotelId Hotel ID
     * @param int $amenityId Amenity ID
     * @return bool
     */
    public function addAmenity($hotelId, $amenityId) {
        $sql = "INSERT IGNORE INTO hotel_amenities (hotel_id, amenity_id) VALUES (:hotel_id, :amenity_id)";
        $this->db->query($sql, [':hotel_id' => $hotelId, ':amenity_id' => $amenityId]);
        return true;
    }

    /**
     * Remove amenity from hotel
     * @param int $hotelId Hotel ID
     * @param int $amenityId Amenity ID
     * @return bool
     */
    public function removeAmenity($hotelId, $amenityId) {
        $sql = "DELETE FROM hotel_amenities WHERE hotel_id = :hotel_id AND amenity_id = :amenity_id";
        $this->db->query($sql, [':hotel_id' => $hotelId, ':amenity_id' => $amenityId]);
        return true;
    }

    /**
     * Get unique cities
     * @return array
     */
    public function getCities() {
        $sql = "SELECT DISTINCT city FROM {$this->table} WHERE city IS NOT NULL AND city != '' ORDER BY city";
        $stmt = $this->db->query($sql);
        return $stmt->fetchAll(PDO::FETCH_COLUMN);
    }

    /**
     * Get unique countries
     * @return array
     */
    public function getCountries() {
        $sql = "SELECT DISTINCT country FROM {$this->table} WHERE country IS NOT NULL AND country != '' ORDER BY country";
        $stmt = $this->db->query($sql);
        return $stmt->fetchAll(PDO::FETCH_COLUMN);
    }

    /**
     * Count hotels
     * @return int
     */
    public function count() {
        $sql = "SELECT COUNT(*) FROM {$this->table}";
        $stmt = $this->db->query($sql);
        return $stmt->fetchColumn();
    }
}
