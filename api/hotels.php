<?php
/**
 * Hotels API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/hotels.php - List all hotels or get single hotel
 * POST /api/hotels.php - Create new hotel
 * PUT /api/hotels.php - Update hotel
 * DELETE /api/hotels.php - Delete hotel
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/Hotel.php';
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
    $hotel = new Hotel();

    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            // Get hotel(s)
            $id = $_GET['id'] ?? null;
            
            if ($id) {
                // Get single hotel
                $result = $hotel->getById($id);
                if ($result) {
                    Response::success($result, 'Hotel retrieved');
                } else {
                    Response::notFound('Hotel not found');
                }
            } else {
                // Get all hotels with filters
                $filters = [
                    'city' => $_GET['city'] ?? null,
                    'country' => $_GET['country'] ?? null,
                    'star_rating' => $_GET['star_rating'] ?? null,
                    'status' => $_GET['status'] ?? 'active',
                    'search' => $_GET['search'] ?? null,
                    'limit' => $_GET['limit'] ?? null,
                    'offset' => $_GET['offset'] ?? null
                ];
                
                $results = $hotel->getAll(array_filter($filters));
                Response::success([
                    'hotels' => $results,
                    'count' => count($results),
                    'cities' => $hotel->getCities(),
                    'countries' => $hotel->getCountries()
                ], 'Hotels retrieved');
            }
            break;

        case 'POST':
            // Create hotel (admin/manager only)
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);

            if (empty($input['name'])) {
                Response::error('Hotel name is required', 400);
            }

            $hotelId = $hotel->create([
                'name' => $input['name'],
                'description' => $input['description'] ?? '',
                'address' => $input['address'] ?? '',
                'city' => $input['city'] ?? '',
                'country' => $input['country'] ?? '',
                'star_rating' => $input['star_rating'] ?? 3,
                'image_url' => $input['image_url'] ?? '',
                'contact_email' => $input['contact_email'] ?? '',
                'contact_phone' => $input['contact_phone'] ?? '',
                'status' => $input['status'] ?? 'active'
            ]);

            // Add amenities if provided
            if (!empty($input['amenities']) && is_array($input['amenities'])) {
                foreach ($input['amenities'] as $amenityId) {
                    $hotel->addAmenity($hotelId, $amenityId);
                }
            }

            $newHotel = $hotel->getById($hotelId);
            Response::success($newHotel, 'Hotel created successfully', 201);
            break;

        case 'PUT':
            // Update hotel (admin/manager only)
            $currentUser = validateAdminAccess();
            if (!$currentUser) {
                Response::unauthorized('Admin or manager access required');
            }

            $input = json_decode(file_get_contents('php://input'), true);
            $id = $input['id'] ?? $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Hotel ID is required', 400);
            }

            // Check if hotel exists
            if (!$hotel->getById($id)) {
                Response::notFound('Hotel not found');
            }

            $hotel->update($id, $input);

            // Update amenities if provided
            if (isset($input['amenities']) && is_array($input['amenities'])) {
                // Remove all current amenities
                $currentAmenities = $hotel->getAmenities($id);
                foreach ($currentAmenities as $amenity) {
                    $hotel->removeAmenity($id, $amenity['id']);
                }
                // Add new amenities
                foreach ($input['amenities'] as $amenityId) {
                    $hotel->addAmenity($id, $amenityId);
                }
            }

            $updatedHotel = $hotel->getById($id);
            Response::success($updatedHotel, 'Hotel updated successfully');
            break;

        case 'DELETE':
            // Delete hotel (admin only)
            $currentUser = validateAdminAccess();
            if (!$currentUser || $currentUser['role'] !== 'admin') {
                Response::forbidden('Admin access required');
            }

            $id = $_GET['id'] ?? null;

            if (!$id) {
                Response::error('Hotel ID is required', 400);
            }

            if (!$hotel->getById($id)) {
                Response::notFound('Hotel not found');
            }

            $hotel->delete($id);
            Response::success(null, 'Hotel deleted successfully');
            break;

        default:
            Response::error('Method not allowed', 405);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
