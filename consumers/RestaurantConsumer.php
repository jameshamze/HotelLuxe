<?php
/**
 * Restaurant Service Consumer
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * Consumes Restaurant Management services from Groups 3, 7
 * API Docs: https://restaurant-management.page.gd/api/service-provider.php
 */

require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../utils/Response.php';

class RestaurantConsumer {
    // Primary API URL
    private $baseUrl = 'https://restaurant-managment-system.free.nf/api/service-provider.php';
    private $apiKey = 'HOTEL_SERVICE_KEY_2025';

    public function __construct() {
        // Base URL and API key for Restaurant Service
    }

    /**
     * Make HTTP request to external service with API key authentication
     */
    private function makeRequest($url, $method = 'GET', $data = null) {
        $ch = curl_init();
        
        curl_setopt($ch, CURLOPT_URL, $url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_TIMEOUT, 15);
        curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
        curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, false);
        
        $headers = [
            'Content-Type: application/json',
            'X-API-Key: ' . $this->apiKey
        ];
        curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);

        if ($method === 'POST') {
            curl_setopt($ch, CURLOPT_POST, true);
            if ($data) {
                curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($data));
            }
        }

        $response = curl_exec($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $error = curl_error($ch);
        curl_close($ch);

        if ($error) {
            error_log("Restaurant API Error: " . $error);
            return null;
        }

        return json_decode($response, true);
    }

    /**
     * Get all restaurants
     * Endpoint: ?action=restaurants
     */
    public function getRestaurants($location = null, $priceRange = null, $rating = null) {
        $url = $this->baseUrl . '?action=restaurants';
        
        $response = $this->makeRequest($url);
        
        if ($response && $response['success'] && !empty($response['data'])) {
            return array_map(function($r) {
                return $this->transformRestaurant($r);
            }, $response['data']);
        }
        
        return $this->getMockRestaurants();
    }

    /**
     * Get restaurant by ID
     * Endpoint: ?action=restaurant_details&id={id}
     */
    public function getRestaurantById($id) {
        $url = $this->baseUrl . '?action=restaurant_details&id=' . $id;
        
        $response = $this->makeRequest($url);
        
        if ($response && $response['success'] && !empty($response['data'])) {
            return $this->transformRestaurant($response['data']);
        }
        
        // Fallback to mock data
        $restaurants = $this->getMockRestaurants();
        foreach ($restaurants as $r) {
            if ($r['id'] == $id) return $r;
        }
        return null;
    }

    /**
     * Check restaurant availability
     * Endpoint: ?action=check_availability&restaurant_id={id}&date={date}&time={time}&guests={count}
     */
    public function checkAvailability($restaurantId, $date, $time, $guests = 2) {
        $url = $this->baseUrl . '?' . http_build_query([
            'action' => 'check_availability',
            'restaurant_id' => $restaurantId,
            'date' => $date,
            'time' => $time,
            'guests' => $guests
        ]);
        
        $response = $this->makeRequest($url);
        
        if ($response && $response['success'] && isset($response['data'])) {
            return $response['data'];
        }
        
        // Return mock availability
        return [
            'available' => true,
            'restaurant_id' => $restaurantId,
            'date' => $date,
            'time' => $time,
            'current_bookings' => rand(5, 15),
            'message' => 'Table available'
        ];
    }

    /**
     * Get restaurant menu
     * Endpoint: ?action=menu&restaurant_id={id}
     */
    public function getMenu($restaurantId) {
        $url = $this->baseUrl . '?action=menu&restaurant_id=' . $restaurantId;
        
        $response = $this->makeRequest($url);
        
        if ($response && $response['success'] && !empty($response['data'])) {
            return $response['data'];
        }
        
        return [];
    }

    /**
     * Search restaurants
     */
    public function searchRestaurants($query, $cuisine = null) {
        $restaurants = $this->getRestaurants();
        return array_filter($restaurants, function($r) use ($query) {
            return stripos($r['name'], $query) !== false || 
                   stripos($r['cuisine'] ?? '', $query) !== false ||
                   stripos($r['location'], $query) !== false;
        });
    }

    /**
     * Book a restaurant table
     * Endpoint: POST ?action=create_reservation
     */
    public function bookTable($restaurantId, $userId, $date, $time, $guests, $specialRequests = '', $customerName = '', $customerEmail = '', $customerPhone = '') {
        $url = $this->baseUrl . '?action=create_reservation';
        
        $data = [
            'restaurant_id' => $restaurantId,
            'customer_name' => $customerName ?: 'Hotel Guest',
            'customer_email' => $customerEmail ?: 'guest@hotelluxe.com',
            'customer_phone' => $customerPhone ?: '',
            'date' => $date,
            'time' => $time,
            'guests' => $guests,
            'special_requests' => $specialRequests,
            'external_booking_id' => 'HOTEL-' . strtoupper(substr(md5(time()), 0, 8))
        ];
        
        $response = $this->makeRequest($url, 'POST', $data);
        
        if ($response && $response['success']) {
            return [
                'success' => true,
                'reservation_id' => $response['data']['reservation_id'] ?? rand(1000, 9999),
                'confirmation_code' => $response['data']['confirmation_code'] ?? 'REST-' . strtoupper(substr(md5(time()), 0, 8)),
                'status' => $response['data']['status'] ?? 'pending',
                'message' => $response['data']['message'] ?? 'Reservation created successfully'
            ];
        }

        // Return mock booking confirmation
        return [
            'success' => true,
            'reservation_id' => rand(1000, 9999),
            'confirmation_code' => 'REST-' . strtoupper(substr(md5(time()), 0, 8)),
            'status' => 'pending',
            'message' => 'Reservation request submitted (Mock)'
        ];
    }

    /**
     * Transform external restaurant data to our format
     */
    private function transformRestaurant($data) {
        return [
            'id' => $data['id'] ?? 0,
            'name' => $data['name'] ?? '',
            'cuisine' => $data['cuisine'] ?? 'International',
            'location' => $data['address'] ?? $data['location'] ?? '',
            'description' => $data['description'] ?? 'Delicious dining experience',
            'price_range' => $data['price_range'] ?? '$$',
            'rating' => floatval($data['rating'] ?? 4.0),
            'image_url' => $data['image'] ?? $data['image_url'] ?? 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
            'opening_hours' => $data['opening_hours'] ?? '11:00 AM - 10:00 PM',
            'capacity' => $data['seating_capacity'] ?? $data['capacity'] ?? 50,
            'contact_phone' => $data['phone'] ?? $data['contact_phone'] ?? '',
            'available_time_slots' => $data['available_time_slots'] ?? ['18:00', '18:30', '19:00', '19:30', '20:00'],
            'provider' => 'Restaurant Service'
        ];
    }

    /**
     * Get mock restaurant data (fallback when external services unavailable)
     */
    private function getMockRestaurants() {
        return [
            [
                'id' => 1,
                'name' => 'La Maison Française',
                'cuisine' => 'French',
                'location' => 'Paris, France',
                'description' => 'Elegant French dining with Eiffel Tower views.',
                'price_range' => 'High',
                'rating' => 4.8,
                'image_url' => 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=800',
                'opening_hours' => '12:00 PM - 11:00 PM',
                'capacity' => 50,
                'provider' => 'Group 3'
            ],
            [
                'id' => 2,
                'name' => 'Sakura Japanese',
                'cuisine' => 'Japanese',
                'location' => 'Tokyo, Japan',
                'description' => 'Authentic Japanese cuisine with fresh sushi and sashimi.',
                'price_range' => 'High',
                'rating' => 4.9,
                'image_url' => 'https://images.unsplash.com/photo-1579027989536-b7b1f875659b?w=800',
                'opening_hours' => '11:00 AM - 10:00 PM',
                'capacity' => 40,
                'provider' => 'Group 7'
            ],
            [
                'id' => 3,
                'name' => 'Arabian Nights',
                'cuisine' => 'Middle Eastern',
                'location' => 'Dubai, UAE',
                'description' => 'Traditional Arabic dishes in a luxurious setting.',
                'price_range' => 'High',
                'rating' => 4.7,
                'image_url' => 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=800',
                'opening_hours' => '1:00 PM - 12:00 AM',
                'capacity' => 80,
                'provider' => 'Group 3'
            ],
            [
                'id' => 4,
                'name' => 'Taverna Mykonos',
                'cuisine' => 'Greek',
                'location' => 'Santorini, Greece',
                'description' => 'Fresh Mediterranean seafood overlooking the caldera.',
                'price_range' => 'Medium',
                'rating' => 4.6,
                'image_url' => 'https://images.unsplash.com/photo-1544148103-0773bf10d330?w=800',
                'opening_hours' => '10:00 AM - 11:00 PM',
                'capacity' => 35,
                'provider' => 'Group 7'
            ],
            [
                'id' => 5,
                'name' => 'Habesha Kitchen',
                'cuisine' => 'Ethiopian',
                'location' => 'Addis Ababa, Ethiopia',
                'description' => 'Authentic Ethiopian cuisine served on traditional injera.',
                'price_range' => 'Low',
                'rating' => 4.5,
                'image_url' => 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?w=800',
                'opening_hours' => '11:00 AM - 10:00 PM',
                'capacity' => 60,
                'provider' => 'Group 3'
            ],
            [
                'id' => 6,
                'name' => 'Warung Bali',
                'cuisine' => 'Indonesian',
                'location' => 'Ubud, Indonesia',
                'description' => 'Traditional Balinese dishes in a tropical garden setting.',
                'price_range' => 'Low',
                'rating' => 4.7,
                'image_url' => 'https://images.unsplash.com/photo-1552566626-52f8b828add9?w=800',
                'opening_hours' => '8:00 AM - 10:00 PM',
                'capacity' => 45,
                'provider' => 'Group 7'
            ]
        ];
    }
}

// Handle API requests
if (basename($_SERVER['PHP_SELF']) === 'RestaurantConsumer.php') {
    Response::handleCors();
    
    $consumer = new RestaurantConsumer();
    
    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            if (!empty($_GET['id'])) {
                // Get single restaurant
                $restaurant = $consumer->getRestaurantById($_GET['id']);
                if ($restaurant) {
                    // Also get menu and reviews if requested
                    if (!empty($_GET['include'])) {
                        $includes = explode(',', $_GET['include']);
                        if (in_array('menu', $includes)) {
                            $restaurant['menu'] = $consumer->getMenu($_GET['id']);
                        }
                        if (in_array('reviews', $includes)) {
                            $restaurant['reviews'] = $consumer->getReviews($_GET['id']);
                        }
                    }
                    Response::success($restaurant, 'Restaurant retrieved');
                } else {
                    Response::notFound('Restaurant not found');
                }
            } elseif (!empty($_GET['availability'])) {
                // Check availability
                $availability = $consumer->checkAvailability(
                    $_GET['restaurant_id'] ?? 0,
                    $_GET['date'] ?? date('Y-m-d'),
                    $_GET['time'] ?? '19:00'
                );
                Response::success($availability, 'Availability checked');
            } elseif (!empty($_GET['search'])) {
                $restaurants = $consumer->searchRestaurants($_GET['search'], $_GET['cuisine'] ?? null);
                Response::success(['restaurants' => array_values($restaurants), 'count' => count($restaurants)], 'Restaurants found');
            } else {
                $restaurants = $consumer->getRestaurants(
                    $_GET['location'] ?? null,
                    $_GET['price_range'] ?? null,
                    $_GET['rating'] ?? null
                );
                Response::success(['restaurants' => $restaurants, 'count' => count($restaurants)], 'Restaurants retrieved');
            }
            break;
            
        case 'POST':
            $input = json_decode(file_get_contents('php://input'), true);
            if (empty($input['restaurant_id']) || empty($input['date']) || empty($input['time'])) {
                Response::error('Restaurant ID, date and time are required', 400);
            }
            $booking = $consumer->bookTable(
                $input['restaurant_id'],
                $input['user_id'] ?? 0,
                $input['date'],
                $input['time'],
                $input['guests'] ?? 2,
                $input['special_requests'] ?? ''
            );
            Response::success($booking, 'Table booked successfully', 201);
            break;
            
        default:
            Response::error('Method not allowed', 405);
    }
}
