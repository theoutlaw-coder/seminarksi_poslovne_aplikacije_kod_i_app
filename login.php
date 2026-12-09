
<?php
require_once 'db.php';

$raw = file_get_contents('php://input');
$input = json_decode($raw, true);

if (!is_array($input) || empty($input)) {
    $input = $_POST;
}

$loginValue = trim($input['email'] ?? ($input['username'] ?? ''));
$password = $input['password'] ?? '';

if ($loginValue === '' || $password === '') {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'message' => 'Potrebno je unijeti e-mail (ili korisničko ime) i lozinku.'
    ]);
    exit;
}

try {
    $stmt = $pdo->prepare(
        'SELECT id, username, email, password, created_at
         FROM users
         WHERE email = :email OR username = :username
         LIMIT 1'
    );

    $stmt->execute([
        ':email' => $loginValue,
        ':username' => $loginValue,
    ]);

    $user = $stmt->fetch();

    if (!$user || !password_verify($password, $user['password'])) {
        http_response_code(401);
        echo json_encode([
            'status' => 'error',
            'message' => 'Pogrešan e-mail ili lozinka.'
        ]);
        exit;
    }

    unset($user['password']);

    http_response_code(200);
    echo json_encode([
        'status' => 'success',
        'message' => 'Prijava je uspješna.',
        'user' => $user
    ]);

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Greška pri prijavi korisnika.'
    ]);
}
