<?php
/**
 * Reports & Analytics API
 * Tourism Management System - Hotel Management (Group 6)
 * 
 * GET /api/reports.php?type=dashboard - Dashboard statistics
 * GET /api/reports.php?type=bookings - Booking reports
 * GET /api/reports.php?type=visitors - Visitor statistics
 */

require_once __DIR__ . '/../utils/Response.php';
require_once __DIR__ . '/../classes/User.php';
require_once __DIR__ . '/../classes/Hotel.php';
require_once __DIR__ . '/../classes/Room.php';
require_once __DIR__ . '/../classes/Booking.php';
require_once __DIR__ . '/../classes/Database.php';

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

// Only accept GET requests
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    Response::error('Method not allowed', 405);
}

$currentUser = validateAdminAccess();
if (!$currentUser) {
    Response::unauthorized('Admin or manager access required');
}

try {
    $type = $_GET['type'] ?? 'dashboard';
    $db = Database::getInstance();

    switch ($type) {
        case 'dashboard':
            // Get overall statistics
            $user = new User();
            $hotel = new Hotel();
            $room = new Room();
            $booking = new Booking();

            $stats = [
                'hotels' => [
                    'total' => $hotel->count(),
                    'cities' => $hotel->getCities(),
                    'countries' => $hotel->getCountries()
                ],
                'rooms' => [
                    'total' => $room->count(),
                    'by_status' => $room->countByStatus()
                ],
                'bookings' => $booking->getStats(),
                'users' => $user->countByRole()
            ];

            Response::success($stats, 'Dashboard statistics retrieved');
            break;

        case 'bookings':
            $booking = new Booking();
            
            // Get booking trends
            $sql = "SELECT 
                        DATE(created_at) as date,
                        COUNT(*) as total_bookings,
                        SUM(CASE WHEN status = 'confirmed' THEN 1 ELSE 0 END) as confirmed,
                        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled,
                        SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed,
                        SUM(total_price) as revenue
                    FROM bookings 
                    WHERE created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)
                    GROUP BY DATE(created_at)
                    ORDER BY date";
            $stmt = $db->query($sql);
            $trends = $stmt->fetchAll();

            // Get top hotels by bookings
            $sql = "SELECT h.id, h.name, h.city, COUNT(b.id) as booking_count, SUM(b.total_price) as total_revenue
                    FROM hotels h
                    LEFT JOIN bookings b ON h.id = b.hotel_id
                    GROUP BY h.id
                    ORDER BY booking_count DESC
                    LIMIT 10";
            $stmt = $db->query($sql);
            $topHotels = $stmt->fetchAll();

            // Get booking status distribution
            $statusCounts = $booking->countByStatus();

            Response::success([
                'trends' => $trends,
                'top_hotels' => $topHotels,
                'status_distribution' => $statusCounts
            ], 'Booking reports retrieved');
            break;

        case 'visitors':
            // Get visitor statistics
            $sql = "SELECT page, SUM(visit_count) as total_visits, MAX(visit_date) as last_visit
                    FROM visitor_stats
                    GROUP BY page
                    ORDER BY total_visits DESC";
            $stmt = $db->query($sql);
            $pageVisits = $stmt->fetchAll();

            // Get daily visits for the last 30 days
            $sql = "SELECT visit_date, SUM(visit_count) as total_visits
                    FROM visitor_stats
                    WHERE visit_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
                    GROUP BY visit_date
                    ORDER BY visit_date";
            $stmt = $db->query($sql);
            $dailyVisits = $stmt->fetchAll();

            Response::success([
                'page_visits' => $pageVisits,
                'daily_visits' => $dailyVisits
            ], 'Visitor statistics retrieved');
            break;

        case 'revenue':
            // Get revenue statistics
            $sql = "SELECT 
                        DATE_FORMAT(created_at, '%Y-%m') as month,
                        COUNT(*) as total_bookings,
                        SUM(total_price) as revenue
                    FROM bookings
                    WHERE status IN ('confirmed', 'completed')
                    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
                    ORDER BY month DESC
                    LIMIT 12";
            $stmt = $db->query($sql);
            $monthlyRevenue = $stmt->fetchAll();

            // Revenue by hotel
            $sql = "SELECT h.id, h.name, SUM(b.total_price) as revenue
                    FROM hotels h
                    LEFT JOIN bookings b ON h.id = b.hotel_id AND b.status IN ('confirmed', 'completed')
                    GROUP BY h.id
                    ORDER BY revenue DESC";
            $stmt = $db->query($sql);
            $hotelRevenue = $stmt->fetchAll();

            Response::success([
                'monthly_revenue' => $monthlyRevenue,
                'hotel_revenue' => $hotelRevenue
            ], 'Revenue statistics retrieved');
            break;

        default:
            Response::error('Invalid report type', 400);
    }
} catch (Exception $e) {
    Response::serverError('Server error: ' . $e->getMessage());
}
