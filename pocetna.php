<?php
require_once 'db.php';

$userId = isset($_GET['user_id']) ? (int) $_GET['user_id'] : 0;

if ($userId <= 0) {
    http_response_code(400);
    echo json_encode([
        'status' => 'error',
        'message' => 'Nedostaje ili je neispravan user_id.'
    ]);
    exit;
}

try {
    $stmt = $pdo->prepare(
        'SELECT
            COUNT(*) AS ukupno_izvoda,
            COALESCE(SUM(uplate), 0) AS uplate,
            COALESCE(SUM(isplate), 0) AS isplate
         FROM izvodi
         WHERE user_id = :user_id'
    );
    $stmt->execute([':user_id' => $userId]);
    $row = $stmt->fetch();

    http_response_code(200);
    echo json_encode([
        'status' => 'success',
        'user_id' => $userId,
        'ukupno_izvoda' => (int) ($row['ukupno_izvoda'] ?? 0),
        'uplate' => (float) ($row['uplate'] ?? 0),
        'isplate' => (float) ($row['isplate'] ?? 0),
    ]);
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'message' => 'Greška pri dohvaćanju podataka o izvodima.'
    ]);
}