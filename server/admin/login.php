<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once dirname(__DIR__) . '/config/database.php';

if (!empty($_SESSION['paw_admin_logged_in'])) {
    header('Location: index.php');
    exit;
}

$error = '';

if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    $username = trim((string)($_POST['username'] ?? ''));
    $password = (string)($_POST['password'] ?? '');

    if ($username === '' || $password === '') {
        $error = 'Please enter both username and password.';
    } else {
        try {
            $pdo = getDbConnection();
            $stmt = $pdo->prepare(
                "SELECT user_id, full_name, username, password_hash, role
                 FROM users
                 WHERE LOWER(username) = LOWER(:username) AND role = 'admin'
                 LIMIT 1"
            );
            $stmt->execute([':username' => $username]);
            $admin = $stmt->fetch();

            if ($admin && password_verify($password, (string)$admin['password_hash'])) {
                $_SESSION['paw_admin_logged_in'] = true;
                $_SESSION['paw_admin_id'] = (int)$admin['user_id'];
                $_SESSION['paw_admin_name'] = (string)$admin['full_name'];
                $_SESSION['paw_admin_username'] = (string)$admin['username'];
                header('Location: index.php');
                exit;
            }
            $error = 'Invalid administrator credentials.';
        } catch (Throwable $e) {
            $error = 'Database error: ' . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin Login — Paw Rescue</title>
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: linear-gradient(135deg, #00796B, #004D40);
      min-height: 100vh;
      margin: 0;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 20px;
    }
    .login-card {
      width: 100%;
      max-width: 400px;
      background: #fff;
      border-radius: 16px;
      padding: 32px 28px;
      box-shadow: 0 18px 40px rgba(0, 0, 0, 0.22);
    }
    .logo {
      text-align: center;
      font-size: 40px;
      margin-bottom: 6px;
    }
    h1 {
      text-align: center;
      font-size: 22px;
      color: #004D40;
      margin: 0 0 6px;
    }
    p.sub {
      text-align: center;
      font-size: 13.5px;
      color: #5F6C7B;
      margin: 0 0 22px;
    }
    .field { margin-bottom: 14px; }
    label { display: block; font-size: 13px; font-weight: 700; color: #334E68; margin-bottom: 5px; }
    input {
      width: 100%;
      box-sizing: border-box;
      padding: 11px 12px;
      border: 1px solid #C5D5D3;
      border-radius: 9px;
      font-size: 14px;
    }
    button {
      width: 100%;
      padding: 12px;
      margin-top: 6px;
      border: none;
      border-radius: 9px;
      background: #00796B;
      color: #fff;
      font-size: 15px;
      font-weight: 700;
      cursor: pointer;
    }
    button:hover { background: #00695C; }
    .err {
      background: #FFEBEE;
      color: #B71C1C;
      padding: 10px 12px;
      border-radius: 8px;
      font-size: 13px;
      margin-bottom: 14px;
    }
    .hint {
      margin-top: 16px;
      background: #E0F2F1;
      color: #004D40;
      padding: 10px 12px;
      border-radius: 8px;
      font-size: 12.5px;
      text-align: center;
    }
  </style>
</head>
<body>
  <div class="login-card">
    <div class="logo">🐾</div>
    <h1>PAW RESCUE ADMIN</h1>
    <p class="sub">Animal Case &amp; Shelter Management System</p>

    <?php if ($error !== ''): ?>
      <div class="err"><?= e($error) ?></div>
    <?php endif; ?>

    <form method="post">
      <div class="field">
        <label for="username">Admin Username</label>
        <input id="username" name="username" type="text" value="<?= e($_POST['username'] ?? 'admin') ?>" required>
      </div>
      <div class="field">
        <label for="password">Password</label>
        <input id="password" name="password" type="password" placeholder="Enter password" required>
      </div>
      <button type="submit">Sign In to Admin Panel</button>
    </form>

    <div class="hint">
      Default Admin: <strong>admin</strong> / <strong>admin123</strong>
    </div>
  </div>
</body>
</html>
