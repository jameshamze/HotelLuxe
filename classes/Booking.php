<?php
/**
 * Booking Model Class
 * Tourism Management System - Hotel Management (Group 6)
 */

require_once __DIR__ . '/Database.php';

class Booking {
    private $db;
    private $table = 'bookings';

    public function __construct() {
        $this->db = Database::getInstance();
    }

    /**
     * Create a new booking
     * @param array $data Booking data
     * @return int Booking ID
     */
    public function create($data) {
        // Calculate total price
        $totalPrice = $this->calculateTotalPrice($data['room_id'], $data['check_in'], $data['check_out']);

        // Determine status: pending for user bookings, confirmed for API bookings
        $defaultStatus = isset($data['user_id']) && $data['user_id'] !== null ? 'pending' : 'confirmed';

        // Build SQL based on whether this is a guest booking or user booking
        $sql = "INSERT INTO {$this->table} (user_id, hotel_id, room_id, check_in, check_out, guests, total_price, status, special_requests, guest_name, guest_email, guest_phone, service_reference) 
                VALUES (:user_id, :hotel_id, :room_id, :check_in, :check_out, :guests, :total_price, :status, :special_requests, :guest_name, :guest_email, :guest_phone, :service_reference)";
        
        $params = [
            ':user_id' => $data['user_id'] ?? null,
            ':hotel_id' => $data['hotel_id'],
            ':room_id' => $data['room_id'],
            ':check_in' => $data['check_in'],
            ':check_out' => $data['check_out'],
            ':guests' => $data['guests'] ?? 1,
            ':total_price' => $totalPrice,
            ':status' => $data['status'] ?? $defaultStatus,  // User bookings: pending, API bookings: confirmed
            ':special_requests' => $data['special_requests'] ?? '',
            ':guest_name' => $data['guest_name'] ?? null,
            ':guest_email' => $data['guest_email'] ?? null,
            ':guest_phone' => $data['guest_phone'] ?? null,
            ':service_reference' => $data['service_reference'] ?? null
        ];

        $this->db->query($sql, $params);
        return $this->db->lastInsertId();
    }

    /**
     * Calculate total price for booking
     * @param int $roomId Room ID
     * @param string $checkIn Check-in date
     * @param string $checkOut Check-out date
     * @return float
     */
    private function calculateTotalPrice($roomId, $checkIn, $checkOut) {
        $sql = "SELECT rt.base_price FROM rooms r
                INNER JOIN room_types rt ON r.room_type_id = rt.id
                WHERE r.id = :room_id";
        $stmt = $this->db->query($sql, [':room_id' => $roomId]);
        $result = $stmt->fetch();

        if ($result) {
            $startDate = new DateTime($checkIn);
            $endDate = new DateTime($checkOut);
            $nights = $startDate->diff($endDate)->days;
            return $result['base_price'] * max(1, $nights);
        }

        return 0;
    }

    /**
     * Get booking by ID
     * @param int $id Booking ID
     * @return array|false
     */
    public function getById($id) {
        $sql = "SELECT b.*, 
                    h.name as hotel_name, h.city as hotel_city, h.country as hotel_country, h.image_url as hotel_image,
                    r.room_number, 
                    rt.name as room_type_name,
                    u.first_name, u.last_name, u.email, u.phone
                FROM {$this->table} b
                INNER JOIN hotels h ON b.hotel_id = h.id
                INNER JOIN rooms r ON b.room_id = r.id
                INNER JOIN room_types rt ON r.room_type_id = rt.id
                LEFT JOIN users u ON b.user_id = u.id
                WHERE b.id = :id";
        $stmt = $this->db->query($sql, [':id' => $id]);
        return $stmt->fetch();
    }

    /**
     * Get all bookings
     * @param array $filters Optional filters
     * @return array
     */
    public function getAll($filters = []) {
        $sql = "SELECT b.*, 
                    h.name as hotel_name, h.city as hotel_city,
                    r.room_number, 
                    rt.name as room_type_name,
                    u.first_name, u.last_name, u.email
                FROM {$this->table} b
                INNER JOIN hotels h ON b.hotel_id = h.id
                INNER JOIN rooms r ON b.room_id = r.id
                INNER JOIN room_types rt ON r.room_type_id = rt.id
                LEFT JOIN users u ON b.user_id = u.id
                WHERE 1=1";
        $params = [];

        if (!empty($filters['user_id'])) {
            $sql .= " AND b.user_id = :user_id";
            $params[':user_id'] = $filters['user_id'];
        }

        if (!empty($filters['hotel_id'])) {
            $sql .= " AND b.hotel_id = :hotel_id";
            $params[':hotel_id'] = $filters['hotel_id'];
        }

        if (!empty($filters['status'])) {
            $sql .= " AND b.status = :status";
            $params[':status'] = $filters['status'];
        }

        if (!empty($filters['from_date'])) {
            $sql .= " AND b.check_in >= :from_date";
            $params[':from_date'] = $filters['from_date'];
        }

        if (!empty($filters['to_date'])) {
            $sql .= " AND b.check_out <= :to_date";
            $params[':to_date'] = $filters['to_date'];
        }

        $sql .= " ORDER BY b.created_at DESC";

        if (!empty($filters['limit'])) {
            $sql .= " LIMIT " . (int)$filters['limit'];
            if (!empty($filters['offset'])) {
                $sql .= " OFFSET " . (int)$filters['offset'];
            }
        }

        $stmt = $this->db->query($sql, $params);
        return $stmt->fetchAll();
    }

    /**
     * Update booking
     * @param int $id Booking ID
     * @param array $data Booking data
     * @return bool
     */
    public function update($id, $data) {
        $fields = [];
        $params = [':id' => $id];

        $allowedFields = ['check_in', 'check_out', 'guests', 'status', 'special_requests'];
        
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
     * Update booking status
     * @param int $id Booking ID
     * @param string $status New status
     * @return bool
     */
    public function updateStatus($id, $status) {
        $sql = "UPDATE {$this->table} SET status = :status WHERE id = :id";
        $this->db->query($sql, [':status' => $status, ':id' => $id]);
        return true;
    }

    /**
     * Delete booking
     * @param int $id Booking ID
     * @return bool
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id = :id";
        $this->db->query($sql, [':id' => $id]);
        return true;
    }

    /**
     * Get bookings by user
     * @param int $userId User ID
     * @return array
     */
    public function getByUser($userId) {
        return $this->getAll(['user_id' => $userId]);
    }

    /**
     * Check if room is available for dates
     * @param int $roomId Room ID
     * @param string $checkIn Check-in date
     * @param string $checkOut Check-out date
     * @param int $excludeBookingId Optional booking ID to exclude
     * @return bool
     */
    public function isRoomAvailable($roomId, $checkIn, $checkOut, $excludeBookingId = null) {
        $sql = "SELECT COUNT(*) FROM {$this->table} 
                WHERE room_id = :room_id 
                AND status IN ('pending', 'confirmed')
                AND ((check_in <= :check_out AND check_out >= :check_in))";
        $params = [
            ':room_id' => $roomId,
            ':check_in' => $checkIn,
            ':check_out' => $checkOut
        ];

        if ($excludeBookingId) {
            $sql .= " AND id != :exclude_id";
            $params[':exclude_id'] = $excludeBookingId;
        }

        $stmt = $this->db->query($sql, $params);
        return $stmt->fetchColumn() == 0;
    }

    /**
     * Count bookings by status
     * @return array
     */
    public function countByStatus() {
        $sql = "SELECT status, COUNT(*) as count FROM {$this->table} GROUP BY status";
        $stmt = $this->db->query($sql);
        return $stmt->fetchAll();
    }

    /**
     * Get booking statistics
     * @return array
     */
    public function getStats() {
        $stats = [];

        // Total bookings
        $sql = "SELECT COUNT(*) as total FROM {$this->table}";
        $stmt = $this->db->query($sql);
        $stats['total'] = $stmt->fetchColumn();

        // Total revenue
        $sql = "SELECT SUM(total_price) as revenue FROM {$this->table} WHERE status IN ('confirmed', 'completed')";
        $stmt = $this->db->query($sql);
        $stats['revenue'] = $stmt->fetchColumn() ?? 0;

        // By status
        $stats['by_status'] = $this->countByStatus();

        // Recent bookings (last 7 days)
        $sql = "SELECT DATE(created_at) as date, COUNT(*) as count 
                FROM {$this->table} 
                WHERE created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
                GROUP BY DATE(created_at)
                ORDER BY date";
        $stmt = $this->db->query($sql);
        $stats['recent'] = $stmt->fetchAll();

        return $stats;
    }

    /**
     * Count total bookings
     * @return int
     */
    public function count() {
        $sql = "SELECT COUNT(*) FROM {$this->table}";
        $stmt = $this->db->query($sql);
        return $stmt->fetchColumn();
    }
}
