<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

try {
    $pdo = getDbConnection();
    $stmt = $pdo->query(
        'SELECT shelter_id, name, phone, address, operating_hours, latitude, longitude
         FROM shelters
         ORDER BY shelter_id ASC'
    );
    $rows = $stmt->fetchAll();

    jsonResponse([
        'status' => 'success',
        'shelters' => $rows,
    ]);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
