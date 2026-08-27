<?php
/**
 * User Profile API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/auth/profile.php - Get current user profile
 * PUT /api/auth/profile.php - Update current user profile
 */

require_once __DIR__ . '/../../utils/Response.php';
require_once __DIR__ . '/../../classes/User.php';

// Handle CORS
Response::handleCors();

// Get authorization header
$headers = getallheaders();
$authHeader = $headers['Authorization'] ?? '';

if (empty($authHeader) || !preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
    Response::unauthorized('Authorization token required');
}

$token = $matches[1];

try {
    $user = new User();
    $currentUser = $user->validateToken($token);

    if (!$currentUser) {
        Response::unauthorized('Invalid or expired token');
    }

    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            // Get user profile
            $userData = $user->getById($currentUser['id']);
            Response::success($userData, 'Profile retrieved');
            break;

        case 'PUT':
            // Update user profile
            $input = json_decode(file_get_contents('php://input'), true);
            
            $user->update($currentUser['id'], [
                'first_name' => $input['first_name'] ?? null,
                'last_name' => $input['last_name'] ?? null,
                'phone' => $input['phone'] ?? null,
                'professional_details' => $input['professional_details'] ?? null
            ]);

            $userData = $user->getById($currentUser['id']);
            Response::success($userData, 'Profile updated');
            break;

        default:
            Response::error('Method not allowed', 405);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
