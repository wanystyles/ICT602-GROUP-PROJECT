<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

try {
    $pdo = getDbConnection();

    $conditions = [];
    $params = [];

    $animalType = trim((string)($_GET['animal_type'] ?? ''));
    if ($animalType !== '' && $animalType !== 'All') {
        $conditions[] = 'animal_type = :animal_type';
        $params[':animal_type'] = $animalType;
    }

    $category = trim((string)($_GET['case_category'] ?? $_GET['category'] ?? ''));
    if ($category !== '' && $category !== 'All') {
        $conditions[] = 'case_category = :case_category';
        $params[':case_category'] = $category;
    }

    $status = trim((string)($_GET['status'] ?? ''));
    if ($status !== '' && $status !== 'All') {
        $conditions[] = 'status = :status';
        $params[':status'] = $status;
    }

    $date = trim((string)($_GET['date'] ?? ''));
    if ($date !== '') {
        $conditions[] = 'DATE(reported_at) = :reported_date';
        $params[':reported_date'] = $date;
    }

    $search = trim((string)($_GET['search'] ?? ''));
    if ($search !== '') {
        $conditions[] = '(username LIKE :q1 OR reporter_name LIKE :q2 OR description LIKE :q3 OR animal_type LIKE :q4 OR case_category LIKE :q5)';
        $like = '%' . $search . '%';
        $params[':q1'] = $like;
        $params[':q2'] = $like;
        $params[':q3'] = $like;
        $params[':q4'] = $like;
        $params[':q5'] = $like;
    }

    $sql = 'SELECT case_id, user_id, username, reporter_name, animal_type, case_category,
                   description, photo_path, latitude, longitude, status, user_agent, reported_at
            FROM animal_cases';
    if (!empty($conditions)) {
        $sql .= ' WHERE ' . implode(' AND ', $conditions);
    }
    $sql .= ' ORDER BY reported_at DESC, case_id DESC';

    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    $rows = $stmt->fetchAll();

    $cases = array_map(static function (array $row): array {
        return [
            'case_id' => (int)$row['case_id'],
            'user_id' => $row['user_id'] !== null ? (string)$row['user_id'] : '',
            'username' => (string)$row['username'],
            'reporter_name' => (string)$row['reporter_name'],
            'animal_type' => (string)$row['animal_type'],
            'case_category' => (string)$row['case_category'],
            'description' => (string)$row['description'],
            'photo_url' => buildPhotoUrl($row['photo_path'] !== null ? (string)$row['photo_path'] : null),
            'latitude' => (float)$row['latitude'],
            'longitude' => (float)$row['longitude'],
            'status' => (string)$row['status'],
            'user_agent' => (string)$row['user_agent'],
            'reported_at' => (string)$row['reported_at'],
        ];
    }, $rows);

    jsonResponse([
        'status' => 'success',
        'count' => count($cases),
        'cases' => $cases,
    ]);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
