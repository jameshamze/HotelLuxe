<?php
/**
 * Database Configuration
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * This configuration supports both local development and production deployment.
 * For production: Create a .env file with your actual credentials.
 */

// =============================================================================
// ENVIRONMENT DETECTION
// =============================================================================

// Load environment variables from .env file if it exists
$envFile = __DIR__ . '/../.env';
if (file_exists($envFile)) {
    $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    foreach ($lines as $line) {
        if (strpos($line, '#') === 0) continue; // Skip comments
        if (strpos($line, '=') !== false) {
            list($key, $value) = explode('=', $line, 2);
            $key = trim($key);
            $value = trim($value);
            if (!empty($key)) {
                putenv("$key=$value");
                $_ENV[$key] = $value;
            }
        }
    }
}

// Application environment (development or production)
define('APP_ENV', getenv('APP_ENV') ?: 'development');
define('IS_PRODUCTION', APP_ENV === 'production');

// =============================================================================
// ERROR REPORTING
// =============================================================================
if (IS_PRODUCTION) {
    error_reporting(0);
    ini_set('display_errors', '0');
    ini_set('log_errors', '1');
} else {
    error_reporting(E_ALL);
    ini_set('display_errors', '1');
}

// =============================================================================
// DATABASE CONFIGURATION
// Auto-detect InfinityFree hosting and use production credentials
// =============================================================================

// Detect if running on InfinityFree (production)
$isInfinityFree = (
    isset($_SERVER['HTTP_HOST']) && strpos($_SERVER['HTTP_HOST'], 'infinityfreeapp.com') !== false
);

if ($isInfinityFree && !getenv('DB_HOST')) {
    // Production: InfinityFree hardcoded credentials (when .env file can't be read)
    define('DB_HOST', 'sql.infinityfree.com');
    define('DB_NAME', 'if0_40756592_tourism_hotel');
    define('DB_USER', 'if0_40756592');
    define('DB_PASS', 'W2XQiGADHJ');
    define('DB_CHARSET', 'utf8mb4');
} else {
    // Development or .env file loaded successfully
    define('DB_HOST', getenv('DB_HOST') ?: 'localhost');
    define('DB_NAME', getenv('DB_NAME') ?: 'tourism_hotel_management');
    define('DB_USER', getenv('DB_USER') ?: 'root');
    define('DB_PASS', getenv('DB_PASS') ?: '');
    define('DB_CHARSET', getenv('DB_CHARSET') ?: 'utf8mb4');
}

// =============================================================================
// API CONFIGURATION
// =============================================================================
$defaultBaseUrl = IS_PRODUCTION 
    ? 'https://' . ($_SERVER['HTTP_HOST'] ?? 'localhost')
    : 'http://localhost/Webservice_project';
    
define('API_BASE_URL', getenv('API_BASE_URL') ?: $defaultBaseUrl);

// Public API Key for external service providers (Tour, Taxi, Restaurant groups)
define('HOTEL_API_KEY', getenv('HOTEL_API_KEY') ?: 'HOTEL_GROUP6_API_KEY_2024');

// Session Configuration
define('SESSION_LIFETIME', (int)(getenv('SESSION_LIFETIME') ?: 86400)); // 24 hours

// =============================================================================
// EXTERNAL SERVICE PROVIDER URLs
// Production URLs are listed FIRST so they are tried before local fallbacks
// =============================================================================

// Tour Management Services (Groups 1, 5, 9)
// API Key required for all requests
define('TOUR_API_KEY', getenv('TOUR_API_KEY') ?: 'demo-api-key');
define('TOUR_SERVICE_URLS', [
    'production' => getenv('TOUR_API_URL') ?: 'https://tour-management-web.onrender.com/api/v1'
]);

// Restaurant Management Services (Groups 3, 7)
define('RESTAURANT_SERVICE_URLS', [
    'production' => getenv('RESTAURANT_API_URL') ?: 'https://restaurantmanagement.xo.je/api'
]);

// Taxi Service Management (Groups 4, 8)
// API Key required for POST requests
define('TAXI_API_KEY', getenv('TAXI_API_KEY') ?: 'TAXI_GROUP_SECURE_KEY_2024');
define('TAXI_SERVICE_URLS', [
    'production' => getenv('TAXI_API_URL') ?: 'https://taxi-system.infinityfreeapp.com/api'
]);
