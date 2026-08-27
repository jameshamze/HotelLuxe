<?php
/**
 * RoomType Model Class
 * Tourism Management System - Hotel Management (Group 6)
 */

require_once __DIR__ . '/Database.php';

class RoomType {
    private $db;
    private $table = 'room_types';

    public function __construct() {
        $this->db = Database::getInstance();
    }

    /**
     * Create a new room type
     * @param array $data Room type data
     * @return int Room type ID
     */
    public function create($data) {
        $sql = "INSERT INTO {$this->table} (hotel_id, name, description, base_price, max_occupancy, image_url) 
                VALUES (:hotel_id, :name, :description, :base_price, :max_occupancy, :image_url)";
        
        $params = [
            ':hotel_id' => $data['hotel_id'],
            ':name' => $data['name'],
            ':description' => $data['description'] ?? '',
            ':base_price' => $data['base_price'],
            ':max_occupancy' => $data['max_occupancy'] ?? 2,
            ':image_url' => $data['image_url'] ?? ''
        ];

        $this->db->query($sql, $params);
        return $this->db->lastInsertId();
    }

    /**
     * Get room type by ID
     * @param int $id Room type ID
     * @return array|false
     */
    public function getById($id) {
        $sql = "SELECT rt.*, h.name as hotel_name,
                    (SELECT COUNT(*) FROM rooms r WHERE r.room_type_id = rt.id) as total_rooms,
                    (SELECT COUNT(*) FROM rooms r WHERE r.room_type_id = rt.id AND r.status = 'available') as available_rooms
                FROM {$this->table} rt
                INNER JOIN hotels h ON rt.hotel_id = h.id
                WHERE rt.id = :id";
        $stmt = $this->db->query($sql, [':id' => $id]);
        return $stmt->fetch();
    }

    /**
     * Get all room types
     * @param int $hotelId Optional hotel ID filter
     * @return array
     */
    public function getAll($hotelId = null) {
        $sql = "SELECT rt.*, h.name as hotel_name,
                    (SELECT COUNT(*) FROM rooms r WHERE r.room_type_id = rt.id) as total_rooms,
                    (SELECT COUNT(*) FROM rooms r WHERE r.room_type_id = rt.id AND r.status = 'available') as available_rooms
                FROM {$this->table} rt
                INNER JOIN hotels h ON rt.hotel_id = h.id";
        $params = [];

        if ($hotelId) {
            $sql .= " WHERE rt.hotel_id = :hotel_id";
            $params[':hotel_id'] = $hotelId;
        }

        $sql .= " ORDER BY h.name, rt.name";
        $stmt = $this->db->query($sql, $params);
        return $stmt->fetchAll();
    }

    /**
     * Update room type
     * @param int $id Room type ID
     * @param array $data Room type data
     * @return bool
     */
    public function update($id, $data) {
        $fields = [];
        $params = [':id' => $id];

        $allowedFields = ['name', 'description', 'base_price', 'max_occupancy', 'image_url'];
        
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
     * Delete room type
     * @param int $id Room type ID
     * @return bool
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id = :id";
        $this->db->query($sql, [':id' => $id]);
        return true;
    }

    /**
     * Check room availability for dates
     * @param int $roomTypeId Room type ID
     * @param string $checkIn Check-in date
     * @param string $checkOut Check-out date
     * @return array Available rooms
     */
    public function getAvailableRooms($roomTypeId, $checkIn, $checkOut) {
        $sql = "SELECT r.* FROM rooms r 
                WHERE r.room_type_id = :room_type_id 
                AND r.status = 'available'
                AND r.id NOT IN (
                    SELECT b.room_id FROM bookings b 
                    WHERE b.status IN ('pending', 'confirmed')
                    AND ((b.check_in <= :check_out AND b.check_out >= :check_in))
                )";
        
        $stmt = $this->db->query($sql, [
            ':room_type_id' => $roomTypeId,
            ':check_in' => $checkIn,
            ':check_out' => $checkOut
        ]);
        return $stmt->fetchAll();
    }
}
