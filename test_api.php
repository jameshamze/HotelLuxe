<?php
/**
 * API Test Script - Debug External Service Connections
 */

header('Content-Type: application/json');

require_once __DIR__ . '/config/config.php';

$results = [];

// Test Tour API
$tourUrl = 'https://tour-management-web.onrender.com/api/v1/tours.php';
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $tourUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 15);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, false);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'X-API-KEY: demo-api-key'
]);
$tourResponse = curl_exec($ch);
$tourError = curl_error($ch);
$tourHttpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

$results['tour'] = [
    'url' => $tourUrl,
    'http_code' => $tourHttpCode,
    'error' => $tourError ?: null,
    'data' => json_decode($tourResponse, true),
    'raw_length' => strlen($tourResponse)
];

// Test Restaurant API
$restUrl = 'https://restaurantmanagement.ct.ws/api/restaurants/index.php';
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $restUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 15);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, false);
curl_setopt($ch, CURLOPT_HTTPHEADER, ['Content-Type: application/json']);
$restResponse = curl_exec($ch);
$restError = curl_error($ch);
$restHttpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

$results['restaurant'] = [
    'url' => $restUrl,
    'http_code' => $restHttpCode,
    'error' => $restError ?: null,
    'data' => json_decode($restResponse, true),
    'raw_length' => strlen($restResponse)
];

// Test Taxi API
$taxiUrl = 'https://taxi-system.infinityfreeapp.com/api/services.php';
$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $taxiUrl);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_TIMEOUT, 15);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
curl_setopt($ch, CURLOPT_SSL_VERIFYHOST, false);
curl_setopt($ch, CURLOPT_HTTPHEADER, [
    'Content-Type: application/json',
    'X-API-KEY: TAXI_GROUP_SECURE_KEY_2024'
]);
$taxiResponse = curl_exec($ch);
$taxiError = curl_error($ch);
$taxiHttpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

$results['taxi'] = [
    'url' => $taxiUrl,
    'http_code' => $taxiHttpCode,
    'error' => $taxiError ?: null,
    'data' => json_decode($taxiResponse, true),
    'raw_length' => strlen($taxiResponse)
];

echo json_encode($results, JSON_PRETTY_PRINT);
