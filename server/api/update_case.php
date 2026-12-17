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
    $existingStmt = $pdo->prepare('SELECT * FROM animal_cases WHERE case_id = :id LIMIT 1');
    $existingStmt->execute([':id' => $caseId]);
    $existing = $existingStmt->fetch();

    if (!$existing) {
        jsonResponse(['status' => 'error', 'message' => 'Animal case not found.'], 404);
    }

    $animalType = trim((string)($input['animal_type'] ?? $existing['animal_type']));
    $caseCategory = trim((string)($input['case_category'] ?? $existing['case_category']));
    $description = trim((string)($input['description'] ?? $existing['description']));
    $status = trim((string)($input['status'] ?? $existing['status']));
    $latitude = isset($input['latitude']) ? (float)$input['latitude'] : (float)$existing['latitude'];
    $longitude = isset($input['longitude']) ? (float)$input['longitude'] : (float)$existing['longitude'];

    $validStatuses = ['New', 'Rescue in Progress', 'Rescued'];
    if (!in_array($status, $validStatuses, true)) {
        jsonResponse(['status' => 'error', 'message' => 'Invalid status value.'], 400);
    }

    $photoPath = $existing['photo_path'] !== null ? (string)$existing['photo_path'] : null;
    $newPhoto = saveUploadedPhoto(
        $_FILES['photo'] ?? null,
        isset($input['photo_base64']) ? (string)$input['photo_base64'] : null,
        isset($input['photo_filename']) ? (string)$input['photo_filename'] : null
    );
    if ($newPhoto !== null) {
        deletePhotoFile($photoPath);
        $photoPath = $newPhoto;
    }

    $update = $pdo->prepare(
        'UPDATE animal_cases
         SET animal_type = :animal_type,
             case_category = :case_category,
             description = :description,
             status = :status,
             latitude = :latitude,
             longitude = :longitude,
             photo_path = :photo_path
         WHERE case_id = :id'
    );

    $update->execute([
        ':animal_type' => $animalType,
        ':case_category' => $caseCategory,
        ':description' => $description,
        ':status' => $status,
        ':latitude' => $latitude,
        ':longitude' => $longitude,
        ':photo_path' => $photoPath,
        ':id' => $caseId,
    ]);

    jsonResponse([
        'status' => 'success',
        'message' => 'Animal case updated successfully.',
    ]);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
