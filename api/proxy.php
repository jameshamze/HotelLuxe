<?php
/**
 * CORS Proxy for External API Calls
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * This proxy fetches data from external APIs that block direct browser requests
 * due to CORS restrictions or bot detection.
 * 
 * Updated with Group 4 Taxi API integration patterns
 */

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, X-API-KEY, Authorization');

// Prevent PHP warnings from leaking into JSON response
ini_set('display_errors', '0');

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Get the service parameter
$service = $_GET['service'] ?? '';
$action = $_GET['action'] ?? 'list';
$debug = isset($_GET['debug']) && $_GET['debug'] === '1';

// API Keys
$TAXI_API_KEY = 'TAXI_GROUP_SECURE_KEY_2024';
$TOUR_API_KEY = 'demo-api-key';

// External API configurations with multiple endpoints to try
$apis = [
    'restaurant' => [
        'endpoints' => [
            'https://restaurantmanagement.xo.je/api/restaurants/index.php'
        ],
        'headers' => ['Content-Type: application/json']
    ],
    'taxi' => [
        'endpoints' => [
            'https://taxi-system.infinityfreeapp.com/api/services.php',
            'https://taxi-system.infinityfreeapp.com/api/services.php?api_key=' . urlencode($TAXI_API_KEY),
            'https://taxi-system.infinityfreeapp.com/services.php'
        ],
        'headers' => [
            'Content-Type: application/json',
            'X-API-KEY: ' . $TAXI_API_KEY,
            'Api-Key: ' . $TAXI_API_KEY,
            'Authorization: Bearer ' . $TAXI_API_KEY
        ]
    ],
    'tour' => [
        'endpoints' => [
            'https://tour-management-web.onrender.com/api/v1/tours.php'
        ],
        'headers' => [
            'Content-Type: application/json',
            'X-API-KEY: ' . $TOUR_API_KEY
        ]
    ]
];

if (!isset($apis[$service])) {
    echo json_encode(['error' => 'Invalid service. Use: restaurant, taxi, or tour', 'services' => array_keys($apis)]);
    exit();
}

$config = $apis[$service];
$response = null;
$successUrl = null;
$httpCode = 0;
$lastError = null;

// Try each endpoint until one succeeds
foreach ($config['endpoints'] as $url) {
    // Add query parameters if present
    $queryParams = $_GET;
    unset($queryParams['service'], $queryParams['action'], $queryParams['debug']);
    if (!empty($queryParams)) {
        $url .= (strpos($url, '?') !== false ? '&' : '?') . http_build_query($queryParams);
    }

    $ch = curl_init();
    curl_setopt($ch, CURLOPT_URL, $url);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    curl_setopt($ch, CURLOPT_TIMEOUT, 20);
    curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
    curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, false);
    curl_setopt($ch, CURLOPT_FOLLOWLOCATION, true);
    curl_setopt($ch, CURLOPT_HTTPHEADER, $config['headers']);
    
    // Add user agent to mimic browser request
    curl_setopt($ch, CURLOPT_USERAGENT, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36');

    // Handle POST requests
    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
        curl_setopt($ch, CURLOPT_POST, true);
        $input = file_get_contents('php://input');
        if ($input) {
            curl_setopt($ch, CURLOPT_POSTFIELDS, $input);
        }
    }

    $response = curl_exec($ch);
    $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
    $contentType = curl_getinfo($ch, CURLINFO_CONTENT_TYPE);
    $error = curl_error($ch);
    curl_close($ch);

    if ($error) {
        $lastError = $error;
        continue; // Try next endpoint
    }

    // Check if response is HTML (bot detection page)
    if (strpos($contentType, 'text/html') !== false || strpos($response, '<!DOCTYPE') !== false) {
        $lastError = 'HTML response (bot detection)';
        continue; // Try next endpoint
    }

    // Check if valid JSON
    $jsonData = json_decode($response, true);
    if (json_last_error() === JSON_ERROR_NONE) {
        $successUrl = $url;
        break; // Success!
    }
    
    $lastError = 'Invalid JSON';
}

// If all endpoints failed, return fallback indicator
if (!$successUrl) {
    $result = [
        'error' => 'External API returned HTML (bot detection)',
        'use_fallback' => true,
        'service' => $service,
        'last_error' => $lastError
    ];
    if ($debug) {
        $result['tried_endpoints'] = $config['endpoints'];
        $result['http_code'] = $httpCode;
    }
    echo json_encode($result);
    exit();
}

// Parse and format the response
$jsonData = json_decode($response, true);

// Wrap in standard response format
if ($service === 'restaurant' && isset($jsonData['status']) && $jsonData['status'] === 'success') {
    $result = [
        'success' => true,
        'source' => 'external',
        'service' => $service,
        'data' => $jsonData['data']
    ];
} elseif ($service === 'taxi' && is_array($jsonData)) {
    // Taxi API may return array directly or wrapped
    $data = isset($jsonData['data']) ? $jsonData['data'] : $jsonData;
    $result = [
        'success' => true,
        'source' => 'external',
        'service' => $service,
        'data' => $data
    ];
} elseif ($service === 'tour' && isset($jsonData['data'])) {
    $result = [
        'success' => true,
        'source' => 'external',
        'service' => $service,
        'data' => $jsonData['data']
    ];
} else {
    $result = [
        'success' => true,
        'source' => 'external',
        'service' => $service,
        'data' => $jsonData
    ];
}

if ($debug) {
    $result['debug'] = [
        'success_url' => $successUrl,
        'http_code' => $httpCode,
        'endpoints_tried' => count($config['endpoints'])
    ];
}

echo json_encode($result);
