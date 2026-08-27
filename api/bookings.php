<?php
/**
 * Bookings API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/bookings.php - List bookings
 * POST /api/bookings.php - Create new booking
 * PUT /api/bookings.php - Update booking
 * DELETE /api/bookings.php - Cancel/delete booking
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/Booking.php';
require_once __DIR__ . '/../classes/Room.php';
require_once __DIR__ . '/../classes/User.php';

// Handle CORS
Response::handleCors();

/**
 * Get current user from token
 * Supports: Authorization header, X-Auth-Token header, or token query param
 */
function getCurrentUser() {
    $token = null;
    
    // Try Authorization header first
    $headers = getallheaders();
    $authHeader = $headers['Authorization'] ?? '';
    
    if (!empty($authHeader) && preg_match('/Bearer\\s+(.*)$/i', $authHeader, $matches)) {
        $token = $matches[1];
    }
    
    // Fallback: X-Auth-Token header (for hosts that strip Authorization)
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
        return null;
    }

    $user = new User();
    return $user->validateToken($token);
}

/**
 * Validate API key for external service providers
 * Supports: X-API-Key header or api_key query parameter
 */
function validateApiKey() {
    $headers = getallheaders();
    $apiKey = null;
    
    // Try X-API-Key header first
    if (isset($headers['X-API-Key'])) {
        $apiKey = $headers['X-API-Key'];
    }
    
    // Fallback: X-Api-Key (case variation)
    if (!$apiKey && isset($headers['X-Api-Key'])) {
        $apiKey = $headers['X-Api-Key'];
    }
    
    // Fallback: Check $_SERVER directly
    if (!$apiKey && isset($_SERVER['HTTP_X_API_KEY'])) {
        $apiKey = $_SERVER['HTTP_X_API_KEY'];
    }
    
    // Fallback: api_key query parameter
    if (!$apiKey && isset($_GET['api_key'])) {
        $apiKey = $_GET['api_key'];
    }
    
    if (!$apiKey) {
        return false;
    }
    
    // Validate against configured key
    require_once __DIR__ . '/../config/config.php';
    $validKey = defined('HOTEL_API_KEY') ? HOTEL_API_KEY : 'HOTEL_GROUP6_API_KEY_2024';
    
    return $apiKey === $validKey;
}

/**
 * Get authenticated request - supports both user token and API key
 * @return array|null ['type' => 'user'|'api_key', 'data' => user_data|null]
 */
function getAuthenticatedRequest() {
    // First try user token
    $user = getCurrentUser();
    if ($user) {
        return ['type' => 'user', 'data' => $user];
    }
    
    // Then try API key
    if (validateApiKey()) {
        return ['type' => 'api_key', 'data' => null];
    }
    
    return null;
}

try {
    $booking = new Booking();

    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            $currentUser = getCurrentUser();
            
            $id = $_GET['id'] ?? null;
            
            if ($id) {
                $result = $booking->getById($id);
                if ($result) {
                    // Only allow user to see their own bookings or admin/manager to see all
                    if ($currentUser && ($currentUser['id'] == $result['user_id'] || in_array($currentUser['role'], ['admin', 'manager']))) {
                        Response::success($result, 'Booking retrieved');
                    } else {
                        Response::forbidden('Access denied');
                    }
                } else {
                    Response::notFound('Booking not found');
                }
            } else {
                // Get bookings based on role
                $filters = [
                    'hotel_id' => $_GET['hotel_id'] ?? null,
                    'status' => $_GET['status'] ?? null,
                    'from_date' => $_GET['from_date'] ?? null,
                    'to_date' => $_GET['to_date'] ?? null,
                    'limit' => $_GET['limit'] ?? null,
                    'offset' => $_GET['offset'] ?? null
                ];

                // Non-admin users can only see their own bookings
                if (!$currentUser || !in_array($currentUser['role'], ['admin', 'manager'])) {
                    if ($currentUser) {
                        $filters['user_id'] = $currentUser['id'];
                    } else {
                        Response::unauthorized('Authentication required');
                    }
                }
                
                $results = $booking->getAll(array_filter($filters));
                Response::success([
                    'bookings' => $results,
                    'count' => count($results)
                ], 'Bookings retrieved');
            }
            break;

        case 'POST':
            $auth = getAuthenticatedRequest();
            if (!$auth) {
                Response::unauthorized('Authentication required: Provide either user token (Authorization header) or API key (X-API-Key header)');
            }

            $input = json_decode(file_get_contents('php://input'), true);

            // Required fields for all bookings
            if (empty($input['hotel_id']) || empty($input['room_id']) || empty($input['check_in']) || empty($input['check_out'])) {
                Response::error('Hotel ID, room ID, check-in and check-out dates are required', 400);
            }

            // Validate dates
            $checkIn = new DateTime($input['check_in']);
            $checkOut = new DateTime($input['check_out']);
            $today = new DateTime();

            if ($checkIn < $today) {
                Response::error('Check-in date cannot be in the past', 400);
            }

            if ($checkOut <= $checkIn) {
                Response::error('Check-out date must be after check-in date', 400);
            }

            // Check room availability
            if (!$booking->isRoomAvailable($input['room_id'], $input['check_in'], $input['check_out'])) {
                Response::error('Room is not available for the selected dates', 409);
            }

            // Build booking data based on authentication type
            $bookingData = [
                'hotel_id' => $input['hotel_id'],
                'room_id' => $input['room_id'],
                'check_in' => $input['check_in'],
                'check_out' => $input['check_out'],
                'guests' => $input['guests'] ?? 1,
                'special_requests' => $input['special_requests'] ?? ''
            ];

            // Set user_id and guest fields based on auth type
            if ($auth['type'] === 'user') {
                // User booking - set user_id
                $bookingData['user_id'] = $auth['data']['id'];
            } else {
                // API key booking - store as guest booking (optional guest info)
                $bookingData['user_id'] = null;
                $bookingData['guest_name'] = $input['guest_name'] ?? null;
                $bookingData['guest_email'] = $input['guest_email'] ?? null;
                $bookingData['guest_phone'] = $input['guest_phone'] ?? null;
                $bookingData['service_reference'] = $input['service_reference'] ?? null;
            }

            $bookingId = $booking->create($bookingData);
            $newBooking = $booking->getById($bookingId);
            Response::success($newBooking, 'Booking created successfully', 201);
            break;

        case 'PUT':
            $currentUser = getCurrentUser();
            if (!$currentUser) {
                Response::unauthorized('Authentication required');
            }

            $input = json_decode(file_get_contents('php://input'), true);
            $id = $input['id'] ?? $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Booking ID is required', 400);
            }

            $existingBooking = $booking->getById($id);
            if (!$existingBooking) {
                Response::notFound('Booking not found');
            }

            // Only owner or admin/manager can update
            if ($currentUser['id'] != $existingBooking['user_id'] && !in_array($currentUser['role'], ['admin', 'manager'])) {
                Response::forbidden('Access denied');
            }

            // If changing dates, check availability
            if (!empty($input['check_in']) || !empty($input['check_out'])) {
                $newCheckIn = $input['check_in'] ?? $existingBooking['check_in'];
                $newCheckOut = $input['check_out'] ?? $existingBooking['check_out'];

                if (!$booking->isRoomAvailable($existingBooking['room_id'], $newCheckIn, $newCheckOut, $id)) {
                    Response::error('Room is not available for the selected dates', 409);
                }
            }

            $booking->update($id, $input);
            $updated = $booking->getById($id);
            Response::success($updated, 'Booking updated successfully');
            break;

        case 'DELETE':
            $currentUser = getCurrentUser();
            if (!$currentUser) {
                Response::unauthorized('Authentication required');
            }

            $id = $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Booking ID is required', 400);
            }

            $existingBooking = $booking->getById($id);
            if (!$existingBooking) {
                Response::notFound('Booking not found');
            }

            // Only owner or admin can delete/cancel
            if ($currentUser['id'] != $existingBooking['user_id'] && $currentUser['role'] !== 'admin') {
                Response::forbidden('Access denied');
            }

            // Cancel instead of delete for regular users
            if ($currentUser['role'] !== 'admin') {
                $booking->updateStatus($id, 'cancelled');
                Response::success(null, 'Booking cancelled successfully');
            } else {
                $booking->delete($id);
                Response::success(null, 'Booking deleted successfully');
            }
            break;

        default:
            Response::error('Method not allowed', 405);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
