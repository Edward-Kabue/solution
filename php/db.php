<?php
require __DIR__ . '/vendor/autoload.php';

use Dotenv\Dotenv;

// Load .env file using vlucas/phpdotenv
$dotenv = Dotenv::createImmutable(__DIR__);
$dotenv->load();

// Get database parameters from environment with fallbacks
$host = $_ENV['DB_HOST'];
$dbname = $_ENV['DB_NAME'];
$username = $_ENV['DB_USER'];
$password = $_ENV['DB_PASS'];

echo "DB Host: $host" . PHP_EOL;
echo "DB Name: $dbname" . PHP_EOL;
echo "DB User: $username" . PHP_EOL;
//echo "DB Pass: $password" . PHP_EOL;

$db_connect = "mysql:host=$host;dbname=$dbname;charset=utf8mb4";

$options = [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES => false,
    PDO::ATTR_PERSISTENT => false
];

// Connect to database
try {
    $db = new PDO($db_connect, $username, $password, $options);
} catch (PDOException $e) {
    error_log("Database connection failed: " . $e->getMessage());
    die("Database connection error.Check credentials and logs");
}

// Test connection - list all tables
try {
    $stmt = $db->query("SHOW TABLES");
    $tables = $stmt->fetchAll(PDO::FETCH_COLUMN);
    echo "Tables in database:" . PHP_EOL;
    foreach ($tables as $table) {
        echo "  - " . $table . PHP_EOL;
    }
} catch (PDOException $e) {
    error_log("Query failed: " . $e->getMessage());
    echo "Error listing tables." . PHP_EOL;
}
