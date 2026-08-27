<?php
/**
 * User Registration API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * POST /api/auth/register.php
 */

require_once __DIR__ . '/../../utils/Response.php';
require_once __DIR__ . '/../../classes/User.php';

// Handle CORS
Response::handleCors();

// Only accept POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    Response::error('Method not allowed', 405);
}

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (empty($input['email']) || empty($input['password'])) {
    Response::error('Email and password are required', 400);
}

// Validate email format
if (!filter_var($input['email'], FILTER_VALIDATE_EMAIL)) {
    Response::error('Invalid email format', 400);
}

// Validate password length
if (strlen($input['password']) < 6) {
    Response::error('Password must be at least 6 characters', 400);
}

try {
    $user = new User();
    
    // Check if email already exists
    if ($user->emailExists($input['email'])) {
        Response::error('Email already registered', 409);
    }

    // Register user
    $userId = $user->register([
        'email' => $input['email'],
        'password' => $input['password'],
        'role' => $input['role'] ?? 'customer',
        'first_name' => $input['first_name'] ?? '',
        'last_name' => $input['last_name'] ?? '',
        'phone' => $input['phone'] ?? '',
        'professional_details' => $input['professional_details'] ?? ''
    ]);

    if ($userId) {
        $userData = $user->getById($userId);
        Response::success($userData, 'Registration successful', 201);
    } else {
        Response::error('Registration failed', 500);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
