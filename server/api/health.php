<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

try {
    $pdo = getDbConnection();
    $pdo->query('SELECT 1');
    jsonResponse([
        'status' => 'ok',
        'service' => 'Paw Rescue PHP + MySQL API',
        'timestamp' => date('Y-m-d H:i:s'),
    ]);
} catch (Throwable $e) {
    jsonResponse([
        'status' => 'error',
        'message' => 'Database connection failed: ' . $e->getMessage(),
    ], 500);
}
