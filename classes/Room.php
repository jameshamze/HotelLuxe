<?php
/**
 * Room Model Class
 * Tourism Management System - Hotel Management (Group 6)
 */

require_once __DIR__ . '/Database.php';

class Room {
    private $db;
    private $table = 'rooms';

    public function __construct() {
        $this->db = Database::getInstance();
    }

    /**
     * Create a new room
     * @param array $data Room data
     * @return int Room ID
     */
    public function create($data) {
        $sql = "INSERT INTO {$this->table} (hotel_id, room_type_id, room_number, floor, status) 
                VALUES (:hotel_id, :room_type_id, :room_number, :floor, :status)";
        
        $params = [
            ':hotel_id' => $data['hotel_id'],
            ':room_type_id' => $data['room_type_id'],
            ':room_number' => $data['room_number'],
            ':floor' => $data['floor'] ?? 1,
            ':status' => $data['status'] ?? 'available'
        ];

        $this->db->query($sql, $params);
        return $this->db->lastInsertId();
    }

    /**
     * Get room by ID
     * @param int $id Room ID
     * @return array|false
     */
    public function getById($id) {
        $sql = "SELECT r.*, rt.name as room_type_name, rt.base_price, rt.max_occupancy, h.name as hotel_name
                FROM {$this->table} r
                INNER JOIN room_types rt ON r.room_type_id = rt.id
                INNER JOIN hotels h ON r.hotel_id = h.id
                WHERE r.id = :id";
        $stmt = $this->db->query($sql, [':id' => $id]);
        return $stmt->fetch();
    }

    /**
     * Get all rooms with dynamic status based on bookings
     * @param array $filters Optional filters
     * @return array
     */
    public function getAll($filters = []) {
        // Get today's date for status calculation
        $today = date('Y-m-d');
        
        // Calculate dynamic status based on bookings:
        // - maintenance: if room is under maintenance
        // - occupied: if room has an active booking (checked in today)
        // - reserved: if room has confirmed future bookings
        // - available: no bookings
        $sql = "SELECT r.*, rt.name as room_type_name, rt.base_price, rt.max_occupancy, h.name as hotel_name,
                CASE 
                    WHEN r.status = 'maintenance' THEN 'maintenance'
                    WHEN EXISTS (
                        SELECT 1 FROM bookings b 
                        WHERE b.room_id = r.id 
                        AND b.status IN ('confirmed', 'pending')
                        AND b.check_in <= '{$today}' 
                        AND b.check_out > '{$today}'
                    ) THEN 'occupied'
                    WHEN EXISTS (
                        SELECT 1 FROM bookings b 
                        WHERE b.room_id = r.id 
                        AND b.status IN ('confirmed', 'pending')
                        AND b.check_in > '{$today}'
                    ) THEN 'reserved'
                    ELSE 'available'
                END as calculated_status,
                (SELECT GROUP_CONCAT(CONCAT(b.check_in, ' to ', b.check_out) SEPARATOR '; ')
                 FROM bookings b 
                 WHERE b.room_id = r.id 
                 AND b.status IN ('confirmed', 'pending')
                 AND b.check_out >= '{$today}'
                 LIMIT 5
                ) as upcoming_bookings
                FROM {$this->table} r
                INNER JOIN room_types rt ON r.room_type_id = rt.id
                INNER JOIN hotels h ON r.hotel_id = h.id
                WHERE 1=1";
        $params = [];

        if (!empty($filters['hotel_id'])) {
            $sql .= " AND r.hotel_id = :hotel_id";
            $params[':hotel_id'] = $filters['hotel_id'];
        }

        if (!empty($filters['room_type_id'])) {
            $sql .= " AND r.room_type_id = :room_type_id";
            $params[':room_type_id'] = $filters['room_type_id'];
        }

        $sql .= " ORDER BY h.name, r.floor, r.room_number";
        
        $stmt = $this->db->query($sql, $params);
        $rooms = $stmt->fetchAll();
        
        // Filter by status in PHP if needed (more reliable than subquery)
        if (!empty($filters['status'])) {
            $rooms = array_filter($rooms, function($room) use ($filters) {
                return $room['calculated_status'] === $filters['status'];
            });
            $rooms = array_values($rooms); // Re-index array
        }
        
        // Replace stored status with calculated status
        foreach ($rooms as &$room) {
            if (isset($room['calculated_status'])) {
                $room['status'] = $room['calculated_status'];
            }
        }
        
        return $rooms;
    }

    /**
     * Update room
     * @param int $id Room ID
     * @param array $data Room data
     * @return bool
     */
    public function update($id, $data) {
        $fields = [];
        $params = [':id' => $id];

        $allowedFields = ['room_number', 'floor', 'status', 'room_type_id'];
        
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
     * Delete room
     * @param int $id Room ID
     * @return bool
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id = :id";
        $this->db->query($sql, [':id' => $id]);
        return true;
    }

    /**
     * Update room status
     * @param int $id Room ID
     * @param string $status Room status
     * @return bool
     */
    public function updateStatus($id, $status) {
        $sql = "UPDATE {$this->table} SET status = :status WHERE id = :id";
        $this->db->query($sql, [':status' => $status, ':id' => $id]);
        return true;
    }

    /**
     * Get available rooms for date range
     * @param int $hotelId Hotel ID
     * @param string $checkIn Check-in date
     * @param string $checkOut Check-out date
     * @return array
     */
    public function getAvailable($hotelId, $checkIn, $checkOut) {
        $sql = "SELECT r.*, rt.name as room_type_name, rt.base_price, rt.max_occupancy, rt.image_url
                FROM {$this->table} r
                INNER JOIN room_types rt ON r.room_type_id = rt.id
                WHERE r.hotel_id = :hotel_id 
                AND r.status = 'available'
                AND r.id NOT IN (
                    SELECT b.room_id FROM bookings b 
                    WHERE b.status IN ('pending', 'confirmed')
                    AND ((b.check_in <= :check_out AND b.check_out >= :check_in))
                )
                ORDER BY rt.base_price, r.room_number";
        
        $stmt = $this->db->query($sql, [
            ':hotel_id' => $hotelId,
            ':check_in' => $checkIn,
            ':check_out' => $checkOut
        ]);
        return $stmt->fetchAll();
    }

    /**
     * Count rooms by status
     * @param int $hotelId Optional hotel ID filter
     * @return array
     */
    public function countByStatus($hotelId = null) {
        $sql = "SELECT status, COUNT(*) as count FROM {$this->table}";
        $params = [];

        if ($hotelId) {
            $sql .= " WHERE hotel_id = :hotel_id";
            $params[':hotel_id'] = $hotelId;
        }

        $sql .= " GROUP BY status";
        $stmt = $this->db->query($sql, $params);
        return $stmt->fetchAll();
    }

    /**
     * Count total rooms
     * @return int
     */
    public function count() {
        $sql = "SELECT COUNT(*) FROM {$this->table}";
        $stmt = $this->db->query($sql);
        return $stmt->fetchColumn();
    }
}
