<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

$userId = (int)($_GET['user_id'] ?? 0);
$username = trim((string)($_GET['username'] ?? ''));

if ($userId <= 0 && $username === '') {
    jsonResponse(['status' => 'error', 'message' => 'Missing user_id or username.'], 400);
}

try {
    $pdo = getDbConnection();
    if ($userId > 0) {
        $stmt = $pdo->prepare('SELECT user_id, full_name, username, email, role, created_at FROM users WHERE user_id = :id LIMIT 1');
        $stmt->execute([':id' => $userId]);
    } else {
        $stmt = $pdo->prepare('SELECT user_id, full_name, username, email, role, created_at FROM users WHERE LOWER(username) = LOWER(:username) LIMIT 1');
        $stmt->execute([':username' => $username]);
    }

    $user = $stmt->fetch();
    if (!$user) {
        jsonResponse(['status' => 'error', 'message' => 'User not found.'], 404);
    }

    $stats = getUserStats($pdo, (int)$user['user_id'], (string)$user['username']);

    jsonResponse([
        'status' => 'success',
        'user' => [
            'user_id' => (string)$user['user_id'],
            'full_name' => (string)$user['full_name'],
            'username' => (string)$user['username'],
            'email' => (string)$user['email'],
            'role' => $user['role'] === 'admin' ? 'Administrator' : 'Community Rescuer',
            'member_since' => date('F Y', strtotime((string)$user['created_at'])),
            'total_reports' => $stats['total_reports'],
            'animals_rescued' => $stats['animals_rescued'],
        ],
    ]);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
