<?php
declare(strict_types=1);
// Local XAMPP defaults. For personal credentials, use database.local.php (gitignored).
$local = __DIR__ . '/database.local.php';
$settings = file_exists($local) ? require $local : [
    'host' => '127.0.0.1', 'database' => 'bus_reservation_system', 'username' => 'root', 'password' => '',
];
$dsn = sprintf('mysql:host=%s;dbname=%s;charset=utf8mb4', $settings['host'], $settings['database']);
try {
    $pdo = new PDO($dsn, $settings['username'], $settings['password'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    exit('Database connection failed. Check config/database.php and import database/database.sql.');
}
