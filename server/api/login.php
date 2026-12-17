<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    jsonResponse(['status' => 'error', 'message' => 'Method not allowed.'], 405);
}

$input = readRequestInput();
$username = trim((string)($input['username'] ?? ''));
$password = (string)($input['password'] ?? '');

if ($username === '' || $password === '') {
    jsonResponse(['status' => 'error', 'message' => 'Username and password are required.'], 400);
}

try {
    $pdo = getDbConnection();
    $stmt = $pdo->prepare(
        'SELECT user_id, full_name, username, email, password_hash, role, created_at
         FROM users
         WHERE LOWER(username) = LOWER(:username)
         LIMIT 1'
    );
    $stmt->execute([':username' => $username]);
    $user = $stmt->fetch();

    if (!$user || !password_verify($password, (string)$user['password_hash'])) {
        jsonResponse(['status' => 'error', 'message' => 'Invalid username or password.'], 401);
    }

    $stats = getUserStats($pdo, (int)$user['user_id'], (string)$user['username']);
    $memberSince = date('F Y', strtotime((string)$user['created_at']));

    jsonResponse([
        'status' => 'success',
        'message' => 'Login successful.',
        'user' => [
            'user_id' => (string)$user['user_id'],
            'full_name' => (string)$user['full_name'],
            'username' => (string)$user['username'],
            'email' => (string)$user['email'],
            'role' => $user['role'] === 'admin' ? 'Administrator' : 'Community Rescuer',
            'member_since' => $memberSince,
            'total_reports' => $stats['total_reports'],
            'animals_rescued' => $stats['animals_rescued'],
        ],
    ]);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
