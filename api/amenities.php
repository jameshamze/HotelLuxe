<?php
/**
 * Amenities API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/amenities.php - List all amenities
 * POST /api/amenities.php - Create new amenity
 * PUT /api/amenities.php - Update amenity
 * DELETE /api/amenities.php - Delete amenity
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/Amenity.php';
require_once __DIR__ . '/../classes/User.php';

// Handle CORS
Response::handleCors();

/**
 * Validate admin access
 */
function validateAdminAccess() {
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? '';

    if (empty($authHeader) || !preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
        return false;
    }

    $token = $matches[1];
    $user = new User();
    $currentUser = $user->validateToken($token);

    if (!$currentUser || !in_array($currentUser['role'], ['admin', 'manager'])) {
        return false;
    }

    return $currentUser;
}

try {
    $amenity = new Amenity();

    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            $id = $_GET['id'] ?? null;
            
            if ($id) {
                $result = $amenity->getById($id);
                if ($result) {
                    Response::success($result, 'Amenity retrieved');
                } else {
                    Response::notFound('Amenity not found');
                }
            } else {
                $results = $amenity->getAll();
                Response::success([
                    'amenities' => $results,
                    'count' => count($results)
                ], 'Amenities retrieved');
            }
            break;

        case 'POST':
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);

            if (empty($input['name'])) {
                Response::error('Amenity name is required', 400);
            }

            $id = $amenity->create([
                'name' => $input['name'],
                'icon' => $input['icon'] ?? '',
                'description' => $input['description'] ?? ''
            ]);

            $newAmenity = $amenity->getById($id);
            Response::success($newAmenity, 'Amenity created successfully', 201);
            break;

        case 'PUT':
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);
            $id = $input['id'] ?? $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Amenity ID is required', 400);
            }

            if (!$amenity->getById($id)) {
                Response::notFound('Amenity not found');
            }

            $amenity->update($id, $input);
            $updated = $amenity->getById($id);
            Response::success($updated, 'Amenity updated successfully');
            break;

        case 'DELETE':
            $currentUser = validateAdminAccess();
            if (!$currentUser || $currentUser['role'] !== 'admin') {
                Response::forbidden('Admin access required');
            }

            $id = $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Amenity ID is required', 400);
            }

            if (!$amenity->getById($id)) {
                Response::notFound('Amenity not found');
            }

            $amenity->delete($id);
            Response::success(null, 'Amenity deleted successfully');
            break;

        default:
            Response::error('Method not allowed', 405);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
