<?php
/**
 * Amenity Model Class
 * Tourism Management System - Hotel Management (Group 6)
 */

require_once __DIR__ . '/Database.php';

class Amenity {
    private $db;
    private $table = 'amenities';

    public function __construct() {
        $this->db = Database::getInstance();
    }

    /**
     * Create a new amenity
     * @param array $data Amenity data
     * @return int Amenity ID
     */
    public function create($data) {
        $sql = "INSERT INTO {$this->table} (name, icon, description) VALUES (:name, :icon, :description)";
        
        $params = [
            ':name' => $data['name'],
            ':icon' => $data['icon'] ?? '',
            ':description' => $data['description'] ?? ''
        ];

        $this->db->query($sql, $params);
        return $this->db->lastInsertId();
    }

    /**
     * Get amenity by ID
     * @param int $id Amenity ID
     * @return array|false
     */
    public function getById($id) {
        $sql = "SELECT * FROM {$this->table} WHERE id = :id";
        $stmt = $this->db->query($sql, [':id' => $id]);
        return $stmt->fetch();
    }

    /**
     * Get all amenities
     * @return array
     */
    public function getAll() {
        $sql = "SELECT * FROM {$this->table} ORDER BY name";
        $stmt = $this->db->query($sql);
        return $stmt->fetchAll();
    }

    /**
     * Update amenity
     * @param int $id Amenity ID
     * @param array $data Amenity data
     * @return bool
     */
    public function update($id, $data) {
        $fields = [];
        $params = [':id' => $id];

        $allowedFields = ['name', 'icon', 'description'];
        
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
     * Delete amenity
     * @param int $id Amenity ID
     * @return bool
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id = :id";
        $this->db->query($sql, [':id' => $id]);
        return true;
    }
}
