<?php
/**
 * Rooms API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/rooms.php - List all rooms
 * POST /api/rooms.php - Create new room
 * PUT /api/rooms.php - Update room
 * DELETE /api/rooms.php - Delete room
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/Room.php';
require_once __DIR__ . '/../classes/User.php';

// Handle CORS
Response::handleCors();

/**
 * Validate admin/manager access
 * Supports: Authorization header, X-Auth-Token header, token query param
 */
function validateAdminAccess() {
    $token = null;
    
    // Try Authorization header first
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? '';
    
    if (!empty($authHeader) && preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
        $token = $matches[1];
    }
    
    // Fallback: X-Auth-Token header
    if (!$token && isset($headers['X-Auth-Token'])) {
        $token = $headers['X-Auth-Token'];
    }
    
    // Fallback: Check $_SERVER directly
    if (!$token && isset($_SERVER['HTTP_X_AUTH_TOKEN'])) {
        $token = $_SERVER['HTTP_X_AUTH_TOKEN'];
    }
    
    // Fallback: token query parameter
    if (!$token && isset($_GET['token'])) {
        $token = $_GET['token'];
    }
    
    if (!$token) {
        return false;
    }

    $user = new User();
    $currentUser = $user->validateToken($token);

    if (!$currentUser || !in_array($currentUser['role'], ['admin', 'manager'])) {
        return false;
    }

    return $currentUser;
}

try {
    $room = new Room();

    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            $id = $_GET['id'] ?? null;
            
            if ($id) {
                $result = $room->getById($id);
                if ($result) {
                    Response::success($result, 'Room retrieved');
                } else {
                    Response::notFound('Room not found');
                }
            } else {
                // Check for availability query
                if (!empty($_GET['hotel_id']) && !empty($_GET['check_in']) && !empty($_GET['check_out'])) {
                    $results = $room->getAvailable($_GET['hotel_id'], $_GET['check_in'], $_GET['check_out']);
                    Response::success([
                        'rooms' => $results,
                        'count' => count($results)
                    ], 'Available rooms retrieved');
                } else {
                    // Get all rooms with filters
                    $filters = [
                        'hotel_id' => $_GET['hotel_id'] ?? null,
                        'room_type_id' => $_GET['room_type_id'] ?? null,
                        'status' => $_GET['status'] ?? null,
                        'floor' => $_GET['floor'] ?? null
                    ];
                    
                    $results = $room->getAll(array_filter($filters));
                    Response::success([
                        'rooms' => $results,
                        'count' => count($results),
                        'status_counts' => $room->countByStatus($_GET['hotel_id'] ?? null)
                    ], 'Rooms retrieved');
                }
            }
            break;

        case 'POST':
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);

            if (empty($input['hotel_id']) || empty($input['room_type_id']) || empty($input['room_number'])) {
                Response::error('Hotel ID, room type ID, and room number are required', 400);
            }

            $id = $room->create([
                'hotel_id' => $input['hotel_id'],
                'room_type_id' => $input['room_type_id'],
                'room_number' => $input['room_number'],
                'floor' => $input['floor'] ?? 1,
                'status' => $input['status'] ?? 'available'
            ]);

            $newRoom = $room->getById($id);
            Response::success($newRoom, 'Room created successfully', 201);
            break;

        case 'PUT':
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);
            $id = $input['id'] ?? $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Room ID is required', 400);
            }

            if (!$room->getById($id)) {
                Response::notFound('Room not found');
            }

            $room->update($id, $input);
            $updated = $room->getById($id);
            Response::success($updated, 'Room updated successfully');
            break;

        case 'DELETE':
            $currentUser = validateAdminAccess();
            if (!$currentUser || $currentUser['role'] !== 'admin') {
                Response::forbidden('Admin access required');
            }

            $id = $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Room ID is required', 400);
            }

            if (!$room->getById($id)) {
                Response::notFound('Room not found');
            }

            $room->delete($id);
            Response::success(null, 'Room deleted successfully');
            break;

        default:
            Response::error('Method not allowed', 405);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
