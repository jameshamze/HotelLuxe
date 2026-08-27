<?php
/**
 * User Login API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * POST /api/auth/login.php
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

try {
    $user = new User();
    $result = $user->login($input['email'], $input['password']);

    if ($result) {
        Response::success([
            'user' => $result,
            'token' => $result['session_token']
        ], 'Login successful');
    } else {
        Response::error('Invalid email or password', 401);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
