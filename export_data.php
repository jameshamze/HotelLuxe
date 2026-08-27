<?php
/**
 * Export Database Data as Clean INSERT Statements
 * For InfinityFree Production Import
 */

$host = 'localhost';
$user = 'root';
$pass = '';
$db = 'tourism_hotel_management';

try {
    $pdo = new PDO("mysql:host=$host;dbname=$db;charset=utf8mb4", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    
    $output = "-- Tourism Hotel Management - Production Data\n";
    $output .= "-- Generated: " . date('Y-m-d H:i:s') . "\n\n";
    
    // Tables to export in order (respecting foreign keys)
    $tables = ['users', 'hotels', 'room_types', 'amenities', 'hotel_amenities', 'rooms', 'bookings'];
    
    foreach ($tables as $table) {
        $output .= "-- Table: $table\n";
        
        // Get all data
        $stmt = $pdo->query("SELECT * FROM $table");
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        
        if (empty($rows)) {
            $output .= "-- No data\n\n";
            continue;
        }
        
        foreach ($rows as $row) {
            $columns = array_keys($row);
            $values = array_values($row);
            
            // Escape values
            $escapedValues = array_map(function($val) use ($pdo) {
                if ($val === null) {
                    return 'NULL';
                }
                return $pdo->quote($val);
            }, $values);
            
            $output .= "INSERT INTO `$table` (`" . implode('`, `', $columns) . "`) VALUES (" . implode(', ', $escapedValues) . ");\n";
        }
        
        $output .= "\n";
    }
    
    // Save to file
    file_put_contents('production_data_clean.sql', $output);
    echo "✅ Data exported successfully!\n";
    echo "📁 File: production_data_clean.sql\n";
    echo "📊 Tables exported: " . implode(', ', $tables) . "\n";
    
} catch (PDOException $e) {
    die("❌ Error: " . $e->getMessage() . "\n");
}
?>
