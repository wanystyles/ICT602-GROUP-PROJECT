<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    jsonResponse(['status' => 'error', 'message' => 'Method not allowed.'], 405);
}

$input = readRequestInput();

$userIdRaw = trim((string)($input['user_id'] ?? ''));
$userId = is_numeric($userIdRaw) && (int)$userIdRaw > 0 ? (int)$userIdRaw : null;
$username = trim((string)($input['username'] ?? 'guest'));
$reporterName = trim((string)($input['reporter_name'] ?? $username));
$animalType = trim((string)($input['animal_type'] ?? ''));
$caseCategory = trim((string)($input['case_category'] ?? ''));
$description = trim((string)($input['description'] ?? ''));
$latitude = isset($input['latitude']) ? (float)$input['latitude'] : null;
$longitude = isset($input['longitude']) ? (float)$input['longitude'] : null;
$status = trim((string)($input['status'] ?? 'New'));
$reportedAt = trim((string)($input['reported_at'] ?? ''));

// Automatically capture User-Agent from request body or HTTP header
$userAgent = trim((string)($input['user_agent'] ?? ''));
if ($userAgent === '') {
    $userAgent = (string)($_SERVER['HTTP_USER_AGENT'] ?? 'Paw Rescue Mobile App');
}
$userAgent = substr($userAgent, 0, 250);

if ($animalType === '' || $caseCategory === '' || $description === '') {
    jsonResponse([
        'status' => 'error',
        'message' => 'Animal type, case category, and description are required.',
    ], 400);
}

if ($latitude === null || $longitude === null) {
    jsonResponse([
        'status' => 'error',
        'message' => 'GPS latitude and longitude are required.',
    ], 400);
}

$validStatuses = ['New', 'Rescue in Progress', 'Rescued'];
if (!in_array($status, $validStatuses, true)) {
    $status = 'New';
}

if ($reportedAt === '' || strtotime($reportedAt) === false) {
    $reportedAt = date('Y-m-d H:i:s');
} else {
    $reportedAt = date('Y-m-d H:i:s', strtotime($reportedAt));
}

try {
    $pdo = getDbConnection();

    // Ensure foreign key validity if user_id was supplied
    if ($userId !== null) {
        $uStmt = $pdo->prepare('SELECT user_id, username, full_name FROM users WHERE user_id = :id LIMIT 1');
        $uStmt->execute([':id' => $userId]);
        $uRow = $uStmt->fetch();
        if ($uRow) {
            $username = (string)$uRow['username'];
            $reporterName = (string)$uRow['full_name'];
        } else {
            $userId = null;
        }
    }

    $photoPath = saveUploadedPhoto(
        $_FILES['photo'] ?? null,
        isset($input['photo_base64']) ? (string)$input['photo_base64'] : null,
        isset($input['photo_filename']) ? (string)$input['photo_filename'] : null
    );

    $stmt = $pdo->prepare(
        'INSERT INTO animal_cases
            (user_id, username, reporter_name, animal_type, case_category, description,
             photo_path, latitude, longitude, status, user_agent, reported_at)
         VALUES
            (:user_id, :username, :reporter_name, :animal_type, :case_category, :description,
             :photo_path, :latitude, :longitude, :status, :user_agent, :reported_at)'
    );

    $stmt->execute([
        ':user_id' => $userId,
        ':username' => $username,
        ':reporter_name' => $reporterName,
        ':animal_type' => $animalType,
        ':case_category' => $caseCategory,
        ':description' => $description,
        ':photo_path' => $photoPath,
        ':latitude' => $latitude,
        ':longitude' => $longitude,
        ':status' => $status,
        ':user_agent' => $userAgent,
        ':reported_at' => $reportedAt,
    ]);

    $caseId = (int)$pdo->lastInsertId();

    jsonResponse([
        'status' => 'success',
        'message' => 'Animal case report submitted successfully.',
        'case' => [
            'case_id' => $caseId,
            'user_id' => $userId !== null ? (string)$userId : '',
            'username' => $username,
            'reporter_name' => $reporterName,
            'animal_type' => $animalType,
            'case_category' => $caseCategory,
            'description' => $description,
            'photo_url' => buildPhotoUrl($photoPath),
            'latitude' => $latitude,
            'longitude' => $longitude,
            'status' => $status,
            'user_agent' => $userAgent,
            'reported_at' => $reportedAt,
        ],
    ], 201);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
