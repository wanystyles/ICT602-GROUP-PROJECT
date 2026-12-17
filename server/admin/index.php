<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/layout.php';
require_once dirname(__DIR__) . '/config/database.php';

requireAdminLogin();

$pdo = getDbConnection();

$totalUsers = (int)$pdo->query("SELECT COUNT(*) FROM users WHERE role = 'user'")->fetchColumn();
$totalReports = (int)$pdo->query('SELECT COUNT(*) FROM animal_cases')->fetchColumn();
$openCases = (int)$pdo->query("SELECT COUNT(*) FROM animal_cases WHERE status IN ('New', 'Rescue in Progress')")->fetchColumn();
$animalsRescued = (int)$pdo->query("SELECT COUNT(*) FROM animal_cases WHERE status = 'Rescued'")->fetchColumn();

$recentStmt = $pdo->query(
    'SELECT case_id, username, reporter_name, animal_type, case_category, status, reported_at
     FROM animal_cases
     ORDER BY reported_at DESC, case_id DESC
     LIMIT 10'
);
$recentReports = $recentStmt->fetchAll();

renderAdminHeader('Dashboard', 'dashboard');
?>
<div class="page-header">
  <div>
    <h1>Dashboard Overview</h1>
    <p class="subtitle">Real-time summary of crowdsourced stray animal reports and rescue progress.</p>
  </div>
  <div style="display: flex; gap: 10px;">
    <a href="create_report.php" class="btn btn-primary">+ Add Animal Case</a>
    <a href="reports.php" class="btn btn-secondary">Manage All Reports</a>
  </div>
</div>

<div class="stats-grid">
  <div class="stat-card">
    <div class="stat-label">Total Users</div>
    <div class="stat-value"><?= $totalUsers ?></div>
  </div>
  <div class="stat-card accent">
    <div class="stat-label">Total Reports</div>
    <div class="stat-value"><?= $totalReports ?></div>
  </div>
  <div class="stat-card danger">
    <div class="stat-label">Open Cases</div>
    <div class="stat-value"><?= $openCases ?></div>
  </div>
  <div class="stat-card success">
    <div class="stat-label">Animals Rescued</div>
    <div class="stat-value"><?= $animalsRescued ?></div>
  </div>
</div>

<div class="card">
  <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px;">
    <h2 style="font-size: 18px; color: #004D40;">Recent Reports</h2>
    <a href="reports.php" class="btn btn-sm btn-secondary">View All &rarr;</a>
  </div>
  <div class="table-wrap">
    <table>
      <thead>
        <tr>
          <th>ID</th>
          <th>User</th>
          <th>Animal</th>
          <th>Category</th>
          <th>Date &amp; Time</th>
          <th>Status</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($recentReports)): ?>
          <tr>
            <td colspan="7" style="text-align: center; color: #666; padding: 24px;">
              No animal case reports yet.
            </td>
          </tr>
        <?php else: ?>
          <?php foreach ($recentReports as $row): ?>
            <tr>
              <td><strong>#<?= (int)$row['case_id'] ?></strong></td>
              <td>
                <div><strong><?= e((string)$row['reporter_name']) ?></strong></div>
                <div style="font-size: 12px; color: #666;">@<?= e((string)$row['username']) ?></div>
              </td>
              <td><?= e((string)$row['animal_type']) ?></td>
              <td><?= e((string)$row['case_category']) ?></td>
              <td><?= e(date('d/m/Y H:i', strtotime((string)$row['reported_at']))) ?></td>
              <td>
                <span class="badge <?= statusBadgeClass((string)$row['status']) ?>">
                  <?= e((string)$row['status']) ?>
                </span>
              </td>
              <td>
                <a href="report_details.php?id=<?= (int)$row['case_id'] ?>" class="btn btn-sm btn-primary">View / Edit</a>
              </td>
            </tr>
          <?php endforeach; ?>
        <?php endif; ?>
      </tbody>
    </table>
  </div>
</div>
<?php renderAdminFooter(); ?>
