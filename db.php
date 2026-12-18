<?php
header('Content-Type: application/json; charset=utf-8');

$host = 'localhost';
$port = '3306';
$db   = 'app_seminarski_register_login';
$user = 'root';
$pass = 'Lukix'; // upišite lozinku za root ako je koristite u MySQL96

$dsn = "mysql:host=$host;port=$port;dbname=$db;charset=utf8mb4";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    $pdo = new PDO($dsn, $user, $pass, $options);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Greška pri spajanju na bazu podataka.'
    ]);
    exit;
}