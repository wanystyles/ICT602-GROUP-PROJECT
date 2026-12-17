<?php
declare(strict_types=1);

function renderAdminHeader(string $pageTitle, string $activeNav = 'dashboard'): void
{
    $adminName = $_SESSION['paw_admin_name'] ?? 'Administrator';
    ?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><?= e($pageTitle) ?> — Paw Rescue Admin Panel</title>
  <style>
    :root {
      --primary: #00796B;
      --primary-dark: #004D40;
      --primary-light: #E0F2F1;
      --accent: #FF8F00;
      --bg: #F4F7F8;
      --surface: #FFFFFF;
      --border: #DCE6E5;
      --text: #1F2933;
      --muted: #5F6C7B;
      --danger: #C62828;
      --success: #2E7D32;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.5;
    }
    .topbar {
      background: linear-gradient(135deg, var(--primary), var(--primary-dark));
      color: #fff;
      padding: 14px 24px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      flex-wrap: wrap;
      gap: 12px;
      box-shadow: 0 2px 8px rgba(0, 0, 0, 0.12);
    }
    .brand {
      display: flex;
      align-items: center;
      gap: 10px;
      font-size: 19px;
      font-weight: 800;
      letter-spacing: 0.4px;
      color: #fff;
      text-decoration: none;
    }
    .brand-icon {
      width: 34px;
      height: 34px;
      border-radius: 9px;
      background: rgba(255, 255, 255, 0.18);
      display: inline-flex;
      align-items: center;
      justify-content: center;
      font-size: 18px;
    }
    .nav {
      display: flex;
      align-items: center;
      gap: 6px;
      flex-wrap: wrap;
    }
    .nav a {
      color: rgba(255, 255, 255, 0.88);
      text-decoration: none;
      padding: 8px 14px;
      border-radius: 8px;
      font-size: 14px;
      font-weight: 600;
      transition: background 0.15s;
    }
    .nav a:hover, .nav a.active {
      background: rgba(255, 255, 255, 0.2);
      color: #fff;
    }
    .nav .logout-link {
      background: rgba(198, 40, 40, 0.85);
      color: #fff;
      margin-left: 8px;
    }
    .nav .logout-link:hover { background: #B71C1C; }
    .container {
      max-width: 1240px;
      margin: 24px auto;
      padding: 0 20px 40px;
    }
    .page-header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      flex-wrap: wrap;
      gap: 12px;
      margin-bottom: 20px;
    }
    .page-header h1 {
      font-size: 24px;
      color: var(--primary-dark);
    }
    .subtitle {
      color: var(--muted);
      font-size: 14px;
    }
    .card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 14px;
      padding: 20px;
      margin-bottom: 20px;
      box-shadow: 0 1px 3px rgba(0, 0, 0, 0.04);
    }
    .stats-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
      gap: 16px;
      margin-bottom: 24px;
    }
    .stat-card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 14px;
      padding: 20px;
      border-top: 4px solid var(--primary);
    }
    .stat-card.accent { border-top-color: var(--accent); }
    .stat-card.danger { border-top-color: var(--danger); }
    .stat-card.success { border-top-color: var(--success); }
    .stat-label {
      font-size: 13px;
      color: var(--muted);
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: 0.4px;
    }
    .stat-value {
      font-size: 32px;
      font-weight: 800;
      color: var(--text);
      margin-top: 6px;
    }
    .btn {
      display: inline-flex;
      align-items: center;
      justify-content: center;
      gap: 6px;
      padding: 9px 16px;
      border-radius: 9px;
      border: none;
      font-size: 14px;
      font-weight: 600;
      cursor: pointer;
      text-decoration: none;
      transition: opacity 0.15s;
    }
    .btn:hover { opacity: 0.92; }
    .btn-primary { background: var(--primary); color: #fff; }
    .btn-secondary { background: #E9EFF0; color: var(--text); }
    .btn-danger { background: var(--danger); color: #fff; }
    .btn-sm { padding: 6px 11px; font-size: 12.5px; }
    .table-wrap { overflow-x: auto; }
    table {
      width: 100%;
      border-collapse: collapse;
      font-size: 13.5px;
    }
    th, td {
      padding: 11px 12px;
      border-bottom: 1px solid var(--border);
      text-align: left;
      vertical-align: middle;
    }
    th {
      background: #F8FAFA;
      color: var(--muted);
      font-weight: 700;
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: 0.4px;
      white-space: nowrap;
    }
    tr:hover td { background: #FAFCFC; }
    .badge {
      display: inline-block;
      padding: 4px 10px;
      border-radius: 999px;
      font-size: 12px;
      font-weight: 700;
      white-space: nowrap;
    }
    .badge-new { background: #FFEBEE; color: #C62828; }
    .badge-progress { background: #FFF8E1; color: #E65100; }
    .badge-rescued { background: #E8F5E9; color: #2E7D32; }
    .badge-default { background: #ECEFF1; color: #455A64; }
    .filters-form {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(165px, 1fr));
      gap: 12px;
      align-items: end;
    }
    .form-group { display: flex; flex-direction: column; gap: 5px; }
    .form-group label {
      font-size: 12.5px;
      font-weight: 700;
      color: var(--muted);
    }
    input[type="text"], input[type="password"], input[type="date"],
    input[type="number"], input[type="file"], select, textarea {
      width: 100%;
      padding: 9px 12px;
      border: 1px solid #C5D5D3;
      border-radius: 9px;
      font-size: 14px;
      font-family: inherit;
      background: #fff;
    }
    textarea { min-height: 95px; resize: vertical; }
    .alert {
      padding: 12px 16px;
      border-radius: 10px;
      margin-bottom: 16px;
      font-size: 14px;
      font-weight: 600;
    }
    .alert-success { background: #E8F5E9; color: #1B5E20; border: 1px solid #C8E6C9; }
    .alert-error { background: #FFEBEE; color: #B71C1C; border: 1px solid #FFCDD2; }
    .thumb {
      width: 56px;
      height: 56px;
      object-fit: cover;
      border-radius: 8px;
      border: 1px solid var(--border);
      display: block;
    }
    .no-photo {
      width: 56px;
      height: 56px;
      border-radius: 8px;
      background: #F1F5F6;
      color: #8A99A6;
      font-size: 11px;
      display: flex;
      align-items: center;
      justify-content: center;
      text-align: center;
    }
    .actions-cell {
      display: flex;
      gap: 6px;
      flex-wrap: wrap;
      align-items: center;
    }
    .footer {
      text-align: center;
      color: var(--muted);
      font-size: 12.5px;
      margin-top: 24px;
    }
  </style>
</head>
<body>
  <header class="topbar">
    <a class="brand" href="index.php">
      <span class="brand-icon">🐾</span>
      <span>PAW RESCUE ADMIN PANEL</span>
    </a>
    <nav class="nav">
      <a href="index.php" class="<?= $activeNav === 'dashboard' ? 'active' : '' ?>">Dashboard</a>
      <a href="reports.php" class="<?= $activeNav === 'reports' ? 'active' : '' ?>">Animal Case Reports</a>
      <a href="create_report.php" class="<?= $activeNav === 'create' ? 'active' : '' ?>">+ Add Case</a>
      <a href="shelters.php" class="<?= $activeNav === 'shelters' ? 'active' : '' ?>">Shelters</a>
      <span style="color: rgba(255,255,255,0.75); font-size: 13px; margin-left: 8px;">
        Hi, <?= e($adminName) ?>
      </span>
      <a href="logout.php" class="logout-link">Logout</a>
    </nav>
  </header>
  <main class="container">
    <?php
}

function renderAdminFooter(): void
{
    ?>
    <div class="footer">
      &copy; 2026–2027 Paw Rescue Development Team &bull; ICT602 Mobile Technology Server-Side Web Administration
    </div>
  </main>
</body>
</html>
    <?php
}
