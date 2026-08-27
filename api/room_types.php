<?php
/**
 * Room Types API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/room_types.php - List all room types
 * POST /api/room_types.php - Create new room type
 * PUT /api/room_types.php - Update room type
 * DELETE /api/room_types.php - Delete room type
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/RoomType.php';
require_once __DIR__ . '/../classes/User.php';

// Handle CORS
Response::handleCors();

/**
 * Validate admin/manager access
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
    $roomType = new RoomType();

    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            $id = $_GET['id'] ?? null;
            $hotelId = $_GET['hotel_id'] ?? null;
            
            if ($id) {
                $result = $roomType->getById($id);
                if ($result) {
                    // Get available rooms for dates if provided
                    if (!empty($_GET['check_in']) && !empty($_GET['check_out'])) {
                        $result['available_rooms'] = $roomType->getAvailableRooms($id, $_GET['check_in'], $_GET['check_out']);
                    }
                    Response::success($result, 'Room type retrieved');
                } else {
                    Response::notFound('Room type not found');
                }
            } else {
                $results = $roomType->getAll($hotelId);
                Response::success([
                    'room_types' => $results,
                    'count' => count($results)
                ], 'Room types retrieved');
            }
            break;

        case 'POST':
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);

            if (empty($input['hotel_id']) || empty($input['name']) || empty($input['base_price'])) {
                Response::error('Hotel ID, name, and base price are required', 400);
            }

            $id = $roomType->create([
                'hotel_id' => $input['hotel_id'],
                'name' => $input['name'],
                'description' => $input['description'] ?? '',
                'base_price' => $input['base_price'],
                'max_occupancy' => $input['max_occupancy'] ?? 2,
                'image_url' => $input['image_url'] ?? ''
            ]);

            $newRoomType = $roomType->getById($id);
            Response::success($newRoomType, 'Room type created successfully', 201);
            break;

        case 'PUT':
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);
            $id = $input['id'] ?? $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Room type ID is required', 400);
            }

            if (!$roomType->getById($id)) {
                Response::notFound('Room type not found');
            }

            $roomType->update($id, $input);
            $updated = $roomType->getById($id);
            Response::success($updated, 'Room type updated successfully');
            break;

        case 'DELETE':
            $currentUser = validateAdminAccess();
            if (!$currentUser || $currentUser['role'] !== 'admin') {
                Response::forbidden('Admin access required');
            }

            $id = $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Room type ID is required', 400);
            }

            if (!$roomType->getById($id)) {
                Response::notFound('Room type not found');
            }

            $roomType->delete($id);
            Response::success(null, 'Room type deleted successfully');
            break;

        default:
            Response::error('Method not allowed', 405);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
