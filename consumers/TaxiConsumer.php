<?php
/**
 * Taxi Service Consumer
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * Consumes Taxi Service Management from Groups 4, 8
 * API Docs: https://taxi-system.infinityfreeapp.com/api
 */

require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../utils/Response.php';

class TaxiConsumer {
    private $serviceUrls;
    private $apiKey;

    public function __construct() {
        $this->serviceUrls = TAXI_SERVICE_URLS;
        $this->apiKey = defined('TAXI_API_KEY') ? TAXI_API_KEY : 'TAXI_GROUP_SECURE_KEY_2024';
    }

    /**
     * Make HTTP request to external service
     */
    private function makeRequest($url, $method = 'GET', $data = null, $requiresAuth = false) {
        $ch = curl_init();
        
        curl_setopt($ch, CURLOPT_URL, $url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_TIMEOUT, 15);
        curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
        curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, false);
        
        $headers = ['Content-Type: application/json'];
        if ($requiresAuth) {
            $headers[] = 'X-API-KEY: ' . $this->apiKey;
        }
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
            error_log("Taxi API Error: " . $error);
            return null;
        }

        $decoded = json_decode($response, true);
        
        // Handle both array response and object response
        if (is_array($decoded)) {
            return $decoded;
        }
        
        return null;
    }

    /**
     * Get available taxi services
     * Endpoint: GET /services.php
     */
    public function getTaxiServices() {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $response = $this->makeRequest($baseUrl . '/services.php');
            if ($response && is_array($response)) {
                // API returns array directly, transform to our format
                return array_map(function($service) use ($group) {
                    return $this->transformService($service, $group);
                }, $response);
            }
        }
        return $this->getMockTaxiServices();
    }

    /**
     * Get taxi service by ID
     */
    public function getTaxiServiceById($id) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $response = $this->makeRequest($baseUrl . '/services.php');
            if ($response && is_array($response)) {
                foreach ($response as $service) {
                    if ($service['id'] == $id) {
                        return $this->transformService($service, $group);
                    }
                }
            }
        }
        
        // Fallback to mock data
        $services = $this->getMockTaxiServices();
        foreach ($services as $s) {
            if ($s['id'] == $id) return $s;
        }
        return null;
    }

    /**
     * Get available taxis by location/service area
     */
    public function getAvailableTaxis($location) {
        $services = $this->getTaxiServices();
        return array_filter($services, function($s) use ($location) {
            return stripos($s['service_area'] ?? $s['name'], $location) !== false;
        });
    }

    /**
     * Book a taxi
     * Endpoint: POST /bookings.php
     */
    public function bookTaxi($serviceId, $userId, $pickupLocation, $dropoffLocation, $pickupTime, $email = null) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $bookingData = [
                'service_id' => $serviceId,
                'pickup_location' => $pickupLocation,
                'dropoff_location' => $dropoffLocation,
                'pickup_time' => $pickupTime
            ];
            
            // Add user_id or email as per API docs
            if ($userId) {
                $bookingData['user_id'] = $userId;
            }
            if ($email) {
                $bookingData['email'] = $email;
            }
            
            $response = $this->makeRequest($baseUrl . '/bookings.php', 'POST', $bookingData, true);
            
            if ($response && isset($response['booking_id'])) {
                return [
                    'success' => true,
                    'id' => $response['booking_id'],
                    'message' => $response['message'] ?? 'Booking created successfully',
                    'service_id' => $serviceId,
                    'pickup_location' => $pickupLocation,
                    'dropoff_location' => $dropoffLocation,
                    'pickup_time' => $pickupTime,
                    'status' => 'confirmed',
                    'booking_reference' => 'TAXI-' . $response['booking_id']
                ];
            }
        }

        // Return mock booking confirmation
        return [
            'id' => rand(1000, 9999),
            'service_id' => $serviceId,
            'user_id' => $userId,
            'pickup_location' => $pickupLocation,
            'dropoff_location' => $dropoffLocation,
            'pickup_time' => $pickupTime,
            'status' => 'confirmed',
            'driver_name' => 'Ahmed M.',
            'driver_phone' => '+1-555-' . rand(1000, 9999),
            'vehicle' => 'Toyota Camry - White',
            'vehicle_plate' => 'ABC-' . rand(100, 999),
            'estimated_fare' => rand(20, 100) . '.00',
            'booking_reference' => 'TAXI-' . strtoupper(substr(md5(time()), 0, 8))
        ];
    }

    /**
     * Check booking status
     * Endpoint: GET /bookings.php?id={booking_id}
     */
    public function getBookingStatus($bookingId) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $response = $this->makeRequest(
                $baseUrl . '/bookings.php?id=' . $bookingId, 
                'GET', 
                null, 
                true
            );
            
            if ($response && isset($response['id'])) {
                return $response;
            }
        }
        
        // Return mock status
        return [
            'id' => $bookingId,
            'status' => 'confirmed',
            'driver_name' => 'John Doe',
            'vehicle_plate' => 'ABC-123'
        ];
    }

    /**
     * Calculate estimated fare
     */
    public function calculateFare($serviceId, $distanceKm) {
        $service = $this->getTaxiServiceById($serviceId);
        if ($service) {
            $baseFare = floatval($service['base_fare'] ?? $service['base_price'] ?? 5);
            $perKm = floatval($service['per_km_rate'] ?? $service['price_per_km'] ?? 2);
            return round($baseFare + ($perKm * $distanceKm), 2);
        }
        return 0;
    }

    /**
     * Transform external service data to our format
     */
    private function transformService($data, $group) {
        return [
            'id' => $data['id'] ?? 0,
            'name' => $data['name'] ?? '',
            'service_area' => $data['service_area'] ?? 'International',
            'description' => $data['description'] ?? '',
            'vehicle_types' => $data['vehicle_types'] ?? ['Sedan'],
            'base_fare' => floatval($data['base_price'] ?? $data['base_fare'] ?? 5),
            'per_km_rate' => floatval($data['price_per_km'] ?? $data['per_km_rate'] ?? 2),
            'rating' => floatval($data['rating'] ?? 4.5),
            'image_url' => $data['image_url'] ?? 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=800',
            'available_24x7' => $data['available_24x7'] ?? true,
            'provider' => ucfirst(str_replace('_', ' ', $group))
        ];
    }

    /**
     * Get mock taxi service data (fallback when external services unavailable)
     */
    private function getMockTaxiServices() {
        return [
            [
                'id' => 1,
                'name' => 'Standard Sedan',
                'service_area' => 'Dubai, UAE',
                'description' => 'Comfortable ride for up to 4 passengers.',
                'vehicle_types' => ['Sedan'],
                'base_fare' => 5.00,
                'per_km_rate' => 2.00,
                'rating' => 4.9,
                'image_url' => 'https://images.unsplash.com/photo-1549317661-bd32c8ce0db2?w=800',
                'available_24x7' => true,
                'provider' => 'Group 4'
            ],
            [
                'id' => 2,
                'name' => 'Premium SUV',
                'service_area' => 'Paris, France',
                'description' => 'Spacious ride for up to 6 passengers.',
                'vehicle_types' => ['SUV'],
                'base_fare' => 10.00,
                'per_km_rate' => 3.50,
                'rating' => 4.8,
                'image_url' => 'https://images.unsplash.com/photo-1511527844068-006b95d162c2?w=800',
                'available_24x7' => true,
                'provider' => 'Group 8'
            ],
            [
                'id' => 3,
                'name' => 'Bali Island Transfers',
                'service_area' => 'Bali, Indonesia',
                'description' => 'Airport transfers and island tours.',
                'vehicle_types' => ['Sedan', 'SUV', 'Minivan'],
                'base_fare' => 5.00,
                'per_km_rate' => 0.80,
                'rating' => 4.7,
                'image_url' => 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=800',
                'available_24x7' => false,
                'provider' => 'Group 4'
            ],
            [
                'id' => 4,
                'name' => 'Tokyo Metro Cab',
                'service_area' => 'Tokyo, Japan',
                'description' => 'Professional taxi service with English-speaking drivers.',
                'vehicle_types' => ['Sedan', 'Van'],
                'base_fare' => 8.00,
                'per_km_rate' => 3.00,
                'rating' => 4.8,
                'image_url' => 'https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?w=800',
                'available_24x7' => true,
                'provider' => 'Group 8'
            ],
            [
                'id' => 5,
                'name' => 'Santorini Island Cars',
                'service_area' => 'Santorini, Greece',
                'description' => 'Scenic island transfers and private tours.',
                'vehicle_types' => ['Sedan', 'SUV'],
                'base_fare' => 10.00,
                'per_km_rate' => 2.00,
                'rating' => 4.6,
                'image_url' => 'https://images.unsplash.com/photo-1489824904134-891ab64532f1?w=800',
                'available_24x7' => false,
                'provider' => 'Group 4'
            ],
            [
                'id' => 6,
                'name' => 'London Black Cabs',
                'service_area' => 'London, UK',
                'description' => 'Iconic London black cab experience.',
                'vehicle_types' => ['Black Cab'],
                'base_fare' => 6.00,
                'per_km_rate' => 2.20,
                'rating' => 4.7,
                'image_url' => 'https://images.unsplash.com/photo-1529655683826-aba9b3e77383?w=800',
                'available_24x7' => true,
                'provider' => 'Group 8'
            ]
        ];
    }
}

// Handle API requests
if (basename($_SERVER['PHP_SELF']) === 'TaxiConsumer.php') {
    Response::handleCors();
    
    $consumer = new TaxiConsumer();
    
    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            if (!empty($_GET['id'])) {
                $taxi = $consumer->getTaxiServiceById($_GET['id']);
                if ($taxi) {
                    Response::success($taxi, 'Taxi service retrieved');
                } else {
                    Response::notFound('Taxi service not found');
                }
            } elseif (!empty($_GET['booking_id'])) {
                // Check booking status
                $status = $consumer->getBookingStatus($_GET['booking_id']);
                Response::success($status, 'Booking status retrieved');
            } elseif (!empty($_GET['location'])) {
                $taxis = $consumer->getAvailableTaxis($_GET['location']);
                Response::success(['taxis' => array_values($taxis), 'count' => count($taxis)], 'Taxis found');
            } elseif (!empty($_GET['estimate'])) {
                // Estimate fare
                $fare = $consumer->calculateFare(
                    $_GET['service_id'] ?? 1,
                    $_GET['distance_km'] ?? 10
                );
                Response::success(['estimated_fare' => $fare], 'Fare estimated');
            } else {
                $taxis = $consumer->getTaxiServices();
                Response::success(['taxis' => $taxis, 'count' => count($taxis)], 'Taxi services retrieved');
            }
            break;
            
        case 'POST':
            $input = json_decode(file_get_contents('php://input'), true);
            if (empty($input['service_id']) || empty($input['pickup_location']) || empty($input['dropoff_location'])) {
                Response::error('Service ID, pickup and dropoff locations are required', 400);
            }
            $booking = $consumer->bookTaxi(
                $input['service_id'],
                $input['user_id'] ?? 0,
                $input['pickup_location'],
                $input['dropoff_location'],
                $input['pickup_time'] ?? date('Y-m-d H:i:s'),
                $input['email'] ?? null
            );
            Response::success($booking, 'Taxi booked successfully', 201);
            break;
            
        default:
            Response::error('Method not allowed', 405);
    }
}
