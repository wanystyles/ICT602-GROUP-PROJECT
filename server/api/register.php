<?php
declare(strict_types=1);

require_once __DIR__ . '/cors.php';
require_once dirname(__DIR__) . '/config/database.php';

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    jsonResponse(['status' => 'error', 'message' => 'Method not allowed.'], 405);
}

$input = readRequestInput();
$fullName = trim((string)($input['full_name'] ?? ''));
$username = strtolower(trim((string)($input['username'] ?? '')));
$email = trim((string)($input['email'] ?? ''));
$password = (string)($input['password'] ?? '');

if ($fullName === '' || $username === '' || $password === '') {
    jsonResponse(['status' => 'error', 'message' => 'Full name, username, and password are required.'], 400);
}

if (strlen($password) < 6) {
    jsonResponse(['status' => 'error', 'message' => 'Password must be at least 6 characters.'], 400);
}

try {
    $pdo = getDbConnection();
    $check = $pdo->prepare('SELECT user_id FROM users WHERE LOWER(username) = LOWER(:username) LIMIT 1');
    $check->execute([':username' => $username]);
    if ($check->fetch()) {
        jsonResponse(['status' => 'error', 'message' => 'That username is already taken.'], 409);
    }

    $hash = password_hash($password, PASSWORD_BCRYPT);
    $insert = $pdo->prepare(
        'INSERT INTO users (full_name, username, email, password_hash, role)
         VALUES (:full_name, :username, :email, :password_hash, :role)'
    );
    $insert->execute([
        ':full_name' => $fullName,
        ':username' => $username,
        ':email' => $email,
        ':password_hash' => $hash,
        ':role' => 'user',
    ]);

    $userId = (int)$pdo->lastInsertId();

    jsonResponse([
        'status' => 'success',
        'message' => 'Account created successfully.',
        'user' => [
            'user_id' => (string)$userId,
            'full_name' => $fullName,
            'username' => $username,
            'email' => $email,
            'role' => 'Community Rescuer',
            'member_since' => date('F Y'),
            'total_reports' => 0,
            'animals_rescued' => 0,
        ],
    ], 201);
} catch (Throwable $e) {
    jsonResponse(['status' => 'error', 'message' => 'Server error: ' . $e->getMessage()], 500);
}
