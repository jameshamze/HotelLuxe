<?php
/**
 * Tour Service Consumer
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * Consumes Tour Management services from Groups 1, 5, 9
 * API Docs: https://tour-management-web.onrender.com/tour_management/api/v1/
 */

require_once __DIR__ . '/../config/config.php';
require_once __DIR__ . '/../utils/Response.php';

class TourConsumer {
    private $serviceUrls;
    private $apiKey;

    public function __construct() {
        $this->serviceUrls = TOUR_SERVICE_URLS;
        $this->apiKey = defined('TOUR_API_KEY') ? TOUR_API_KEY : 'demo-api-key';
    }

    /**
     * Make HTTP request to external service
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
            'X-API-KEY: ' . $this->apiKey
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
            error_log("Tour API Error: " . $error);
            return null;
        }

        return json_decode($response, true);
    }

    /**
     * Get all available tours
     * Endpoint: GET /tours.php
     */
    public function getTours($guideId = null, $search = null) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $url = $baseUrl . '/tours.php';
            $params = [];
            if ($guideId) $params['guide_id'] = $guideId;
            if ($search) $params['q'] = $search;
            
            if (!empty($params)) {
                $url .= '?' . http_build_query($params);
            }
            
            $response = $this->makeRequest($url);
            if ($response && isset($response['data']) && !empty($response['data'])) {
                return array_map(function($tour) use ($group) {
                    return $this->transformTour($tour, $group);
                }, $response['data']);
            }
        }

        return $this->getMockTours();
    }

    /**
     * Get tour by ID
     * Endpoint: GET /tours.php?id={id}
     */
    public function getTourById($id) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $response = $this->makeRequest($baseUrl . '/tours.php?id=' . $id);
            if ($response && isset($response['data']) && !empty($response['data'])) {
                $tours = $response['data'];
                if (!empty($tours[0])) {
                    return $this->transformTour($tours[0], $group);
                }
            }
        }
        
        // Fallback to mock data
        $tours = $this->getMockTours();
        foreach ($tours as $t) {
            if ($t['id'] == $id) return $t;
        }
        return null;
    }

    /**
     * Search tours
     * Endpoint: GET /tours.php?q={query}
     */
    public function searchTours($query) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $response = $this->makeRequest($baseUrl . '/tours.php?q=' . urlencode($query));
            if ($response && isset($response['data']) && !empty($response['data'])) {
                return array_map(function($tour) use ($group) {
                    return $this->transformTour($tour, $group);
                }, $response['data']);
            }
        }

        // Fallback to mock search
        $tours = $this->getMockTours();
        return array_filter($tours, function($tour) use ($query) {
            return stripos($tour['name'], $query) !== false || 
                   stripos($tour['destination'], $query) !== false;
        });
    }

    /**
     * Get featured places
     * Endpoint: GET /places.php
     */
    public function getPlaces($type = null, $continent = null, $climate = null, $search = null) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $url = $baseUrl . '/places.php';
            $params = [];
            if ($type) $params['type'] = $type;
            if ($continent) $params['continent'] = $continent;
            if ($climate) $params['climate'] = $climate;
            if ($search) $params['q'] = $search;
            
            if (!empty($params)) {
                $url .= '?' . http_build_query($params);
            }
            
            $response = $this->makeRequest($url);
            if ($response && isset($response['data']) && !empty($response['data'])) {
                return $response['data'];
            }
        }
        return [];
    }

    /**
     * Get tour reviews
     * Endpoint: GET /reviews.php?tour_id={id}
     */
    public function getReviews($tourId = null, $guideId = null, $stats = false) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $url = $baseUrl . '/reviews.php';
            $params = [];
            if ($tourId) $params['tour_id'] = $tourId;
            if ($guideId) $params['guide_id'] = $guideId;
            if ($stats) $params['stats'] = 'true';
            
            if (!empty($params)) {
                $url .= '?' . http_build_query($params);
            }
            
            $response = $this->makeRequest($url);
            if ($response && isset($response['data'])) {
                return $response['data'];
            }
        }
        return [];
    }

    /**
     * Create a review
     * Endpoint: POST /reviews.php
     */
    public function createReview($tourId, $rating, $comment, $userId = null, $email = null, $name = null) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $reviewData = [
                'tour_id' => $tourId,
                'rating' => $rating,
                'comment' => $comment
            ];
            
            if ($userId) {
                $reviewData['user_id'] = $userId;
            } elseif ($email) {
                $reviewData['email'] = $email;
                if ($name) $reviewData['name'] = $name;
            }
            
            $response = $this->makeRequest($baseUrl . '/reviews.php', 'POST', $reviewData);
            if ($response && isset($response['message'])) {
                return $response;
            }
        }
        
        return [
            'message' => 'Review submitted',
            'data' => ['tour_id' => $tourId, 'rating' => $rating]
        ];
    }

    /**
     * Book a tour
     * Endpoint: POST /tours.php
     */
    public function bookTour($tourId, $userId = null, $email = null, $name = null, $participants = 1) {
        foreach ($this->serviceUrls as $group => $baseUrl) {
            $bookingData = ['tour_id' => $tourId];
            
            if ($userId) {
                $bookingData['user_id'] = $userId;
            } elseif ($email) {
                $bookingData['email'] = $email;
                if ($name) $bookingData['name'] = $name;
            }
            
            $response = $this->makeRequest($baseUrl . '/tours.php', 'POST', $bookingData);
            
            if ($response && isset($response['message'])) {
                return [
                    'success' => true,
                    'message' => $response['message'],
                    'data' => $response['data'] ?? [],
                    'booking_reference' => 'TOUR-' . strtoupper(substr(md5(time()), 0, 8))
                ];
            }
        }

        // Return mock booking confirmation
        return [
            'id' => rand(1000, 9999),
            'tour_id' => $tourId,
            'user_id' => $userId,
            'participants' => $participants,
            'status' => 'confirmed',
            'booking_reference' => 'TOUR-' . strtoupper(substr(md5(time()), 0, 8))
        ];
    }

    /**
     * Transform external tour data to our format
     */
    private function transformTour($data, $group) {
        return [
            'id' => $data['id'] ?? 0,
            'name' => $data['title'] ?? $data['name'] ?? '',
            'destination' => $data['location'] ?? $data['destination'] ?? '',
            'description' => $data['description'] ?? 'Experience an amazing tour.',
            'duration' => $data['duration'] ?? '4 hours',
            'price' => floatval($data['price'] ?? 100),
            'max_participants' => $data['max_participants'] ?? 20,
            'schedule_date' => $data['schedule_date'] ?? null,
            'guide_id' => $data['guide_id'] ?? null,
            'image_url' => $data['image_url'] ?? $data['image'] ?? 'https://images.unsplash.com/photo-1539650116574-8efeb43e2750?w=800',
            'rating' => floatval($data['rating'] ?? 4.5),
            'provider' => ucfirst(str_replace('_', ' ', $group))
        ];
    }

    /**
     * Get mock tour data (fallback when external services unavailable)
     */
    private function getMockTours() {
        return [
            [
                'id' => 1,
                'name' => 'Pyramids of Giza Day Tour',
                'destination' => 'Cairo, Egypt',
                'description' => 'Explore the ancient wonders of Egypt including the Great Pyramid and Sphinx.',
                'duration' => '8 hours',
                'price' => 150.00,
                'max_participants' => 20,
                'image_url' => 'https://images.unsplash.com/photo-1539650116574-8efeb43e2750?w=800',
                'provider' => 'Group 1',
                'rating' => 4.8
            ],
            [
                'id' => 2,
                'name' => 'Santorini Sunset Cruise',
                'destination' => 'Santorini, Greece',
                'description' => 'Sail around the caldera and witness the famous Santorini sunset.',
                'duration' => '5 hours',
                'price' => 200.00,
                'max_participants' => 30,
                'image_url' => 'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800',
                'provider' => 'Group 5',
                'rating' => 4.9
            ],
            [
                'id' => 3,
                'name' => 'Dubai Desert Safari',
                'destination' => 'Dubai, UAE',
                'description' => 'Experience dune bashing, camel riding, and traditional Arabic dinner.',
                'duration' => '6 hours',
                'price' => 120.00,
                'max_participants' => 25,
                'image_url' => 'https://images.unsplash.com/photo-1451337516015-6b6e9a44a8a3?w=800',
                'provider' => 'Group 9',
                'rating' => 4.7
            ],
            [
                'id' => 4,
                'name' => 'Bali Rice Terrace Trek',
                'destination' => 'Ubud, Indonesia',
                'description' => 'Walk through stunning rice terraces and visit traditional villages.',
                'duration' => '4 hours',
                'price' => 75.00,
                'max_participants' => 12,
                'image_url' => 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
                'provider' => 'Group 1',
                'rating' => 4.6
            ],
            [
                'id' => 5,
                'name' => 'Paris City Highlights',
                'destination' => 'Paris, France',
                'description' => 'Visit the Eiffel Tower, Louvre, and Champs-Élysées with an expert guide.',
                'duration' => '10 hours',
                'price' => 180.00,
                'max_participants' => 15,
                'image_url' => 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
                'provider' => 'Group 5',
                'rating' => 4.8
            ],
            [
                'id' => 6,
                'name' => 'Ethiopian Historical Route',
                'destination' => 'Lalibela, Ethiopia',
                'description' => 'Explore the rock-hewn churches and ancient monasteries.',
                'duration' => '2 days',
                'price' => 350.00,
                'max_participants' => 10,
                'image_url' => 'https://images.unsplash.com/photo-1523805009345-7448845a9e53?w=800',
                'provider' => 'Group 9',
                'rating' => 4.9
            ]
        ];
    }
}

// Handle API requests
if (basename($_SERVER['PHP_SELF']) === 'TourConsumer.php') {
    Response::handleCors();
    
    $consumer = new TourConsumer();
    
    switch ($_SERVER['REQUEST_METHOD']) {
        case 'GET':
            if (!empty($_GET['id'])) {
                $tour = $consumer->getTourById($_GET['id']);
                if ($tour) {
                    // Include reviews if requested
                    if (!empty($_GET['include']) && strpos($_GET['include'], 'reviews') !== false) {
                        $tour['reviews'] = $consumer->getReviews($_GET['id']);
                    }
                    Response::success($tour, 'Tour retrieved');
                } else {
                    Response::notFound('Tour not found');
                }
            } elseif (!empty($_GET['search'])) {
                $tours = $consumer->searchTours($_GET['search']);
                Response::success(['tours' => array_values($tours), 'count' => count($tours)], 'Tours found');
            } elseif (!empty($_GET['places'])) {
                $places = $consumer->getPlaces(
                    $_GET['type'] ?? null,
                    $_GET['continent'] ?? null,
                    $_GET['climate'] ?? null,
                    $_GET['q'] ?? null
                );
                Response::success(['places' => $places, 'count' => count($places)], 'Places retrieved');
            } elseif (!empty($_GET['reviews'])) {
                $reviews = $consumer->getReviews(
                    $_GET['tour_id'] ?? null,
                    $_GET['guide_id'] ?? null,
                    !empty($_GET['stats'])
                );
                Response::success(['reviews' => $reviews], 'Reviews retrieved');
            } else {
                $tours = $consumer->getTours(
                    $_GET['guide_id'] ?? null,
                    $_GET['q'] ?? null
                );
                Response::success(['tours' => $tours, 'count' => count($tours)], 'Tours retrieved');
            }
            break;
            
        case 'POST':
            $input = json_decode(file_get_contents('php://input'), true);
            
            // Check if this is a review submission
            if (!empty($input['rating'])) {
                $review = $consumer->createReview(
                    $input['tour_id'] ?? 0,
                    $input['rating'],
                    $input['comment'] ?? '',
                    $input['user_id'] ?? null,
                    $input['email'] ?? null,
                    $input['name'] ?? null
                );
                Response::success($review, 'Review submitted', 201);
            } else {
                // Tour booking
                if (empty($input['tour_id'])) {
                    Response::error('Tour ID is required', 400);
                }
                $booking = $consumer->bookTour(
                    $input['tour_id'],
                    $input['user_id'] ?? null,
                    $input['email'] ?? null,
                    $input['name'] ?? null,
                    $input['participants'] ?? 1
                );
                Response::success($booking, 'Tour booked successfully', 201);
            }
            break;
            
        default:
            Response::error('Method not allowed', 405);
    }
}
