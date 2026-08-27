<?php
/**
 * User Logout API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * POST /api/auth/logout.php
 */

require_once __DIR__ . '/../../utils/Response.php';
require_once __DIR__ . '/../../classes/User.php';

// Handle CORS
Response::handleCors();

// Only accept POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    Response::error('Method not allowed', 405);
}

// Get authorization header
$headers = getallheaders();
$authHeader = $headers['Authorization'] ?? '';

if (empty($authHeader) || !preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
    Response::error('Authorization token required', 401);
}

$token = $matches[1];

try {
    $user = new User();
    $user->logout($token);
    Response::success(null, 'Logout successful');
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
