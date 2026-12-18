<?php
require_once 'db.php';

$raw = file_get_contents('php://input');
$input = json_decode($raw, true);
if (!is_array($input) || empty($input)) {
    $input = $_POST;
}

$username = trim($input['username'] ?? '');
$email    = trim($input['email'] ?? '');
$password = $input['password'] ?? '';

if ($username === '' || $email === '' || $password === '') {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'message' => 'Potrebno je unijeti korisničko ime, e-mail i lozinku.'
    ]);
    exit;
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'message' => 'E-mail adresa nije ispravna.'
    ]);
    exit;
}

try {
    $stmt = $pdo->prepare('SELECT id FROM users WHERE email = :email OR username = :username LIMIT 1');
    $stmt->execute([
        ':email' => $email,
        ':username' => $username,
    ]);

    if ($stmt->fetch()) {
        http_response_code(409);
        echo json_encode([
            'status' => 'error',
            'message' => 'Korisničko ime ili e-mail već postoji.'
        ]);
        exit;
    }

    $hash = password_hash($password, PASSWORD_DEFAULT);

    $insert = $pdo->prepare(
        'INSERT INTO users (username, email, password) VALUES (:username, :email, :password)'
    );
    $insert->execute([
        ':username' => $username,
        ':email'    => $email,
        ':password' => $hash,
    ]);

    http_response_code(201);
    echo json_encode([
        'status' => 'success',
        'message' => 'Registracija je uspješna.',
        'user' => [
            'id' => (int) $pdo->lastInsertId(),
            'username' => $username,
            'email' => $email,
        ]
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Greška pri upisu korisnika u bazu.'
    ]);
}