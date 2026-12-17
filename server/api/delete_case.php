<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    jsonResponse(['status' => 'error', 'message' => 'Method not allowed.'], 405);
}

$input = readRequestInput();
$caseId = (int)($input['case_id'] ?? 0);

if ($caseId <= 0) {
    jsonResponse(['status' => 'error', 'message' => 'Valid case_id is required.'], 400);
}

try {
    $pdo = getDbConnection();
    $stmt = $pdo->prepare('SELECT photo_path FROM animal_cases WHERE case_id = :id LIMIT 1');
    $stmt->execute([':id' => $caseId]);
    $row = $stmt->fetch();

    if (!$row) {
        jsonResponse(['status' => 'error', 'message' => 'Animal case not found.'], 404);
    }

    $del = $pdo->prepare('DELETE FROM animal_cases WHERE case_id = :id');
    $del->execute([':id' => $caseId]);

    deletePhotoFile($row['photo_path'] !== null ? (string)$row['photo_path'] : null);

    jsonResponse([
        'status' => 'success',
        'message' => 'Animal case deleted successfully.',
    ]);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
