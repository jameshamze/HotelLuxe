<?php
/**
 * User Model Class
 * Tourism Management System - Hotel Management (Group 6)
 */

require_once __DIR__ . '/Database.php';

class User {
    private $db;
    private $table = 'users';

    // User properties
    public $id;
    public $email;
    public $password;
    public $role;
    public $first_name;
    public $last_name;
    public $phone;
    public $professional_details;
    public $session_token;
    public $created_at;

    public function __construct() {
        $this->db = Database::getInstance();
    }

    /**
     * Register a new user
     * @param array $data User data
     * @return int|false User ID or false on failure
     */
    public function register($data) {
        // Check if email already exists
        if ($this->emailExists($data['email'])) {
            return false;
        }

        $sql = "INSERT INTO {$this->table} (email, password, role, first_name, last_name, phone, professional_details) 
                VALUES (:email, :password, :role, :first_name, :last_name, :phone, :professional_details)";
        
        $hashedPassword = password_hash($data['password'], PASSWORD_DEFAULT);
        
        $params = [
            ':email' => $data['email'],
            ':password' => $hashedPassword,
            ':role' => $data['role'] ?? 'customer',
            ':first_name' => $data['first_name'] ?? '',
            ':last_name' => $data['last_name'] ?? '',
            ':phone' => $data['phone'] ?? '',
            ':professional_details' => $data['professional_details'] ?? ''
        ];

        $this->db->query($sql, $params);
        return $this->db->lastInsertId();
    }

    /**
     * Login user
     * @param string $email User email
     * @param string $password User password
     * @return array|false User data or false on failure
     */
    public function login($email, $password) {
        $sql = "SELECT * FROM {$this->table} WHERE email = :email";
        $stmt = $this->db->query($sql, [':email' => $email]);
        $user = $stmt->fetch();

        if ($user && password_verify($password, $user['password'])) {
            // Generate session token
            $token = bin2hex(random_bytes(32));
            $this->updateSessionToken($user['id'], $token);
            
            unset($user['password']); // Don't return password
            $user['session_token'] = $token;
            return $user;
        }

        return false;
    }

    /**
     * Update session token
     * @param int $userId User ID
     * @param string $token Session token
     */
    public function updateSessionToken($userId, $token) {
        $sql = "UPDATE {$this->table} SET session_token = :token WHERE id = :id";
        $this->db->query($sql, [':token' => $token, ':id' => $userId]);
    }

    /**
     * Logout user
     * @param string $token Session token
     * @return bool
     */
    public function logout($token) {
        $sql = "UPDATE {$this->table} SET session_token = NULL WHERE session_token = :token";
        $this->db->query($sql, [':token' => $token]);
        return true;
    }

    /**
     * Validate session token
     * @param string $token Session token
     * @return array|false User data or false
     */
    public function validateToken($token) {
        $sql = "SELECT id, email, role, first_name, last_name, phone FROM {$this->table} WHERE session_token = :token";
        $stmt = $this->db->query($sql, [':token' => $token]);
        return $stmt->fetch();
    }

    /**
     * Check if email exists
     * @param string $email Email to check
     * @return bool
     */
    public function emailExists($email) {
        $sql = "SELECT id FROM {$this->table} WHERE email = :email";
        $stmt = $this->db->query($sql, [':email' => $email]);
        return $stmt->fetch() !== false;
    }

    /**
     * Get user by ID
     * @param int $id User ID
     * @return array|false
     */
    public function getById($id) {
        $sql = "SELECT id, email, role, first_name, last_name, phone, professional_details, created_at 
                FROM {$this->table} WHERE id = :id";
        $stmt = $this->db->query($sql, [':id' => $id]);
        return $stmt->fetch();
    }

    /**
     * Get all users
     * @param string $role Optional role filter
     * @return array
     */
    public function getAll($role = null) {
        $sql = "SELECT id, email, role, first_name, last_name, phone, created_at FROM {$this->table}";
        $params = [];

        if ($role) {
            $sql .= " WHERE role = :role";
            $params[':role'] = $role;
        }

        $sql .= " ORDER BY created_at DESC";
        $stmt = $this->db->query($sql, $params);
        return $stmt->fetchAll();
    }

    /**
     * Update user profile
     * @param int $id User ID
     * @param array $data User data
     * @return bool
     */
    public function update($id, $data) {
        $fields = [];
        $params = [':id' => $id];

        $allowedFields = ['first_name', 'last_name', 'phone', 'professional_details', 'role'];
        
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
     * Delete user
     * @param int $id User ID
     * @return bool
     */
    public function delete($id) {
        $sql = "DELETE FROM {$this->table} WHERE id = :id";
        $this->db->query($sql, [':id' => $id]);
        return true;
    }

    /**
     * Count users by role
     * @return array
     */
    public function countByRole() {
        $sql = "SELECT role, COUNT(*) as count FROM {$this->table} GROUP BY role";
        $stmt = $this->db->query($sql);
        return $stmt->fetchAll();
    }
}
