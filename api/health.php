<?php
/**
 * Health Check API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/health.php - Check system health and database connectivity
 * 
 * Use this endpoint for:
 * - Load balancer health checks
 * - Monitoring system status
 * - Verifying database connectivity after deployment
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/Database.php';

// Handle CORS
Response::handleCors();

// Only allow GET requests
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    Response::error('Method not allowed', 405);
}

$status = [
    'status' => 'healthy',
    'timestamp' => date('c'),
    'environment' => defined('APP_ENV') ? APP_ENV : 'unknown',
    'checks' => []
];

// Check database connectivity
try {
    $db = Database::getInstance();
    $conn = $db->getConnection();
    
    // Quick query to verify connection is working
    $stmt = $conn->query('SELECT 1');
    
    $status['checks']['database'] = [
        'status' => 'connected',
        'host' => defined('DB_HOST') ? DB_HOST : 'unknown'
    ];
} catch (Exception $e) {
    $status['status'] = 'unhealthy';
    $status['checks']['database'] = [
        'status' => 'disconnected',
        'error' => defined('IS_PRODUCTION') && IS_PRODUCTION ? 'Database connection failed' : $e->getMessage()
    ];
}

// Check PHP version
$status['checks']['php'] = [
    'version' => PHP_VERSION,
    'status' => version_compare(PHP_VERSION, '7.4.0', '>=') ? 'ok' : 'warning'
];

// Check required extensions
$requiredExtensions = ['pdo', 'pdo_mysql', 'json', 'curl'];
$missingExtensions = [];
foreach ($requiredExtensions as $ext) {
    if (!extension_loaded($ext)) {
        $missingExtensions[] = $ext;
    }
}
$status['checks']['extensions'] = [
    'status' => empty($missingExtensions) ? 'ok' : 'missing',
    'missing' => $missingExtensions
];

// Return appropriate HTTP status code
$httpCode = $status['status'] === 'healthy' ? 200 : 503;

header('Content-Type: application/json');
http_response_code($httpCode);
echo json_encode($status, JSON_PRETTY_PRINT);
exit;
