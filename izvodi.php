<?php
header('Content-Type: application/json; charset=utf-8');
require_once 'db.php';

$method =$_SERVER['REQUEST_METHOD'] ?? 'GET';

if ($method === 'GET') {$userId = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;

    if ($userId <= 0) {
        http_response_code(400);
        echo json_encode([
            'status' => 'error',
            'message' => 'Nedostaje ili je neispravan user_id.'
        ]);
        exit;
    }

    try {
        $stmt =$pdo->prepare(
            'SELECT id, user_id, naslov, uplate, isplate
             FROM izvodi
             WHERE user_id = :user_id
             ORDER BY id DESC'
        );
        $stmt->execute([':user_id' =>$userId]);
        $izvodi =$stmt->fetchAll();

        http_response_code(200);
        echo json_encode([
            'status' => 'success',
            'user_id' => $userId,
            'izvodi' => $izvodi,
        ]);
    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode([
            'status' => 'error',
            'message' => 'Greška pri dohvaćanju izvoda.'
        ]);
    }
    exit;
}

if ($method === 'POST') {$userId = isset($_POST['user_id']) ? (int)$_POST['user_id'] : 0;

    if ($userId <= 0 \vert{}\vert{} !isset($_FILES['pdf_file'])) {
        http_response_code(400);
        echo json_encode([
            'status' => 'error',
            'message' => 'Nedostaje user_id ili PDF datoteka.'
        ]);
        exit;
    }

    $file =$_FILES['pdf_file'];
    if ($file['error'] !== UPLOAD_ERR_OK) {
        http_response_code(400);
        echo json_encode([
            'status' => 'error',
            'message' => 'Greška pri prijenosu datoteke.'
        ]);
        exit;
    }

    $ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
    if ($ext !== 'pdf') {
        http_response_code(400);
        echo json_encode([
            'status' => 'error',
            'message' => 'Dozvoljen je samo PDF format.'
        ]);
        exit;
    }

    $uploadDir = __DIR__ . '/uploads';
    if (!is_dir($uploadDir)) {
        mkdir($uploadDir, 0775, true);
    }

    $safeName = preg_replace('/[^A-Za-z0-9._-]/', '_', basename($file['name']));$targetName = time() . '_' . $userId . '_' .$safeName;
    $targetPath = $uploadDir . '/' .$targetName;

    if (!move_uploaded_file($file['tmp_name'],$targetPath)) {
        http_response_code(500);
        echo json_encode([
            'status' => 'error',
            'message' => 'Spremanje PDF datoteke na server nije uspjelo.'
        ]);
        exit;
    }

    try {
        $naslov = pathinfo($safeName, PATHINFO_FILENAME);$stmt = $pdo->prepare( 'INSERT INTO izvodi (user_id, naslov, uplate, isplate) VALUES (:user_id, :naslov, :uplate, :isplate)' );$stmt->execute([
            ':user_id' => $userId,
            ':naslov' => $naslov,
            ':uplate' => 0,
            ':isplate' => 0,
        ]);

        http_response_code(201);
        echo json_encode([
            'status' => 'success',
            'message' => 'PDF izvod je uspješno učitan.',
            'id' => (int) $pdo->lastInsertId(),
            'naslov' => $naslov,
        ]);
    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode([
            'status' => 'error',
            'message' => 'Greška pri upisu izvoda u bazu.'
        ]);
    }
    exit;
}

http_response_code(405);
echo json_encode([
    'status' => 'error',
    'message' => 'Metoda nije podržana.'
]);