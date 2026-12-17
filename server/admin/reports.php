<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/layout.php';
require_once dirname(__DIR__) . '/config/database.php';

requireAdminLogin();

$pdo = getDbConnection();
$flashSuccess = '';
$flashError = '';

// Handle Quick Status Update or Delete POST actions
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    $action = (string)($_POST['action'] ?? '');
    $caseId = (int)($_POST['case_id'] ?? 0);

    try {
        if ($action === 'update_status' && $caseId > 0) {
            $newStatus = (string)($_POST['status'] ?? '');
            $validStatuses = ['New', 'Rescue in Progress', 'Rescued'];
            if (in_array($newStatus, $validStatuses, true)) {
                $stmt = $pdo->prepare('UPDATE animal_cases SET status = :status WHERE case_id = :id');
                $stmt->execute([':status' => $newStatus, ':id' => $caseId]);
                $flashSuccess = "Report #{$caseId} status updated to \"{$newStatus}\".";
            }
        } elseif ($action === 'delete' && $caseId > 0) {
            $stmt = $pdo->prepare('SELECT photo_path FROM animal_cases WHERE case_id = :id LIMIT 1');
            $stmt->execute([':id' => $caseId]);
            $row = $stmt->fetch();
            if ($row) {
                $pdo->prepare('DELETE FROM animal_cases WHERE case_id = :id')->execute([':id' => $caseId]);
                deletePhotoFile($row['photo_path'] !== null ? (string)$row['photo_path'] : null);
                $flashSuccess = "Report #{$caseId} deleted permanently.";
            }
        }
    } catch (Throwable $e) {
        $flashError = 'Action failed: ' . $e->getMessage();
    }
}

// Read search & filter query parameters
$search = trim((string)($_GET['search'] ?? ''));
$animalType = trim((string)($_GET['animal_type'] ?? ''));
$category = trim((string)($_GET['case_category'] ?? ''));
$date = trim((string)($_GET['date'] ?? ''));
$status = trim((string)($_GET['status'] ?? ''));

$conditions = [];
$params = [];

if ($search !== '') {
    $conditions[] = '(CAST(case_id AS CHAR) LIKE :s1 OR username LIKE :s2 OR reporter_name LIKE :s3 OR description LIKE :s4 OR user_agent LIKE :s5)';
    $like = '%' . $search . '%';
    $params[':s1'] = $like;
    $params[':s2'] = $like;
    $params[':s3'] = $like;
    $params[':s4'] = $like;
    $params[':s5'] = $like;
}
if ($animalType !== '') {
    $conditions[] = 'animal_type = :animal_type';
    $params[':animal_type'] = $animalType;
}
if ($category !== '') {
    $conditions[] = 'case_category = :case_category';
    $params[':case_category'] = $category;
}
if ($date !== '') {
    $conditions[] = 'DATE(reported_at) = :reported_date';
    $params[':reported_date'] = $date;
}
if ($status !== '') {
    $conditions[] = 'status = :status';
    $params[':status'] = $status;
}

$sql = 'SELECT * FROM animal_cases';
if (!empty($conditions)) {
    $sql .= ' WHERE ' . implode(' AND ', $conditions);
}
$sql .= ' ORDER BY reported_at DESC, case_id DESC';

$stmt = $pdo->prepare($sql);
$stmt->execute($params);
$reports = $stmt->fetchAll();

$animalTypes = ['Dog', 'Cat', 'Bird', 'Wildlife', 'Other'];
$categories = [
    'Injured Stray',
    'Abandoned Pet',
    'Trapped Animal',
    'Lost Pet',
    'Suspected Cruelty',
    'Wildlife in Distress',
];
$statuses = ['New', 'Rescue in Progress', 'Rescued'];

renderAdminHeader('Animal Case Reports', 'reports');
?>
<div class="page-header">
  <div>
    <h1>Animal Case Reports</h1>
    <p class="subtitle">Search, filter, inspect photos, update rescue status, or manage all submitted cases.</p>
  </div>
  <a href="create_report.php" class="btn btn-primary">+ Add Animal Case</a>
</div>

<?php if ($flashSuccess !== ''): ?>
  <div class="alert alert-success"><?= e($flashSuccess) ?></div>
<?php endif; ?>
<?php if ($flashError !== ''): ?>
  <div class="alert alert-error"><?= e($flashError) ?></div>
<?php endif; ?>

<div class="card">
  <form method="get" class="filters-form">
    <div class="form-group">
      <label for="search">Search</label>
      <input id="search" name="search" type="text" placeholder="Username, ID, description..." value="<?= e($search) ?>">
    </div>
    <div class="form-group">
      <label for="animal_type">Animal Type</label>
      <select id="animal_type" name="animal_type">
        <option value="">All Animals</option>
        <?php foreach ($animalTypes as $type): ?>
          <option value="<?= e($type) ?>" <?= $animalType === $type ? 'selected' : '' ?>><?= e($type) ?></option>
        <?php endforeach; ?>
      </select>
    </div>
    <div class="form-group">
      <label for="case_category">Case Category</label>
      <select id="case_category" name="case_category">
        <option value="">All Categories</option>
        <?php foreach ($categories as $cat): ?>
          <option value="<?= e($cat) ?>" <?= $category === $cat ? 'selected' : '' ?>><?= e($cat) ?></option>
        <?php endforeach; ?>
      </select>
    </div>
    <div class="form-group">
      <label for="date">Report Date</label>
      <input id="date" name="date" type="date" value="<?= e($date) ?>">
    </div>
    <div class="form-group">
      <label for="status">Status</label>
      <select id="status" name="status">
        <option value="">All Statuses</option>
        <?php foreach ($statuses as $st): ?>
          <option value="<?= e($st) ?>" <?= $status === $st ? 'selected' : '' ?>><?= e($st) ?></option>
        <?php endforeach; ?>
      </select>
    </div>
    <div style="display: flex; gap: 8px;">
      <button type="submit" class="btn btn-primary" style="flex: 1;">Filter</button>
      <a href="reports.php" class="btn btn-secondary">Reset</a>
    </div>
  </form>
</div>

<div class="card">
  <div style="margin-bottom: 12px; font-size: 13.5px; color: #5F6C7B;">
    Showing <strong><?= count($reports) ?></strong> report(s)
  </div>
  <div class="table-wrap">
    <table>
      <thead>
        <tr>
          <th>ID</th>
          <th>Photo</th>
          <th>User</th>
          <th>Date &amp; Time</th>
          <th>User-Agent</th>
          <th>Animal / Category</th>
          <th>Description</th>
          <th>GPS Coordinates</th>
          <th>Status</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($reports)): ?>
          <tr>
            <td colspan="10" style="text-align: center; padding: 28px; color: #666;">
              No animal case reports match your search criteria.
            </td>
          </tr>
        <?php else: ?>
          <?php foreach ($reports as $row): ?>
            <?php $photoUrl = $row['photo_path'] ? '../' . ltrim((string)$row['photo_path'], '/') : null; ?>
            <tr>
              <td><strong>#<?= (int)$row['case_id'] ?></strong></td>
              <td>
                <?php if ($photoUrl): ?>
                  <a href="report_details.php?id=<?= (int)$row['case_id'] ?>">
                    <img class="thumb" src="<?= e($photoUrl) ?>" alt="Case photo">
                  </a>
                <?php else: ?>
                  <div class="no-photo">No Photo</div>
                <?php endif; ?>
              </td>
              <td>
                <div><strong><?= e((string)$row['reporter_name']) ?></strong></div>
                <div style="font-size: 12px; color: #666;">@<?= e((string)$row['username']) ?></div>
              </td>
              <td style="white-space: nowrap;">
                <?= e(date('d/m/Y', strtotime((string)$row['reported_at']))) ?><br>
                <span style="font-size: 12px; color: #666;"><?= e(date('H:i', strtotime((string)$row['reported_at']))) ?></span>
              </td>
              <td style="max-width: 150px; font-size: 12px; color: #555;">
                <?= e((string)$row['user_agent']) ?>
              </td>
              <td>
                <strong><?= e((string)$row['animal_type']) ?></strong><br>
                <span style="font-size: 12px; color: #00796B;"><?= e((string)$row['case_category']) ?></span>
              </td>
              <td style="max-width: 220px;">
                <?= e(mb_strimwidth((string)$row['description'], 0, 90, '...')) ?>
              </td>
              <td style="white-space: nowrap; font-family: monospace; font-size: 12px;">
                <?= number_format((float)$row['latitude'], 4) ?>,<br>
                <?= number_format((float)$row['longitude'], 4) ?>
              </td>
              <td>
                <form method="post" style="display: flex; flex-direction: column; gap: 5px; min-width: 145px;">
                  <input type="hidden" name="action" value="update_status">
                  <input type="hidden" name="case_id" value="<?= (int)$row['case_id'] ?>">
                  <span class="badge <?= statusBadgeClass((string)$row['status']) ?>">
                    <?= e((string)$row['status']) ?>
                  </span>
                  <div style="display: flex; gap: 4px;">
                    <select name="status" style="padding: 4px 6px; font-size: 12px;">
                      <?php foreach ($statuses as $st): ?>
                        <option value="<?= e($st) ?>" <?= $row['status'] === $st ? 'selected' : '' ?>><?= e($st) ?></option>
                      <?php endforeach; ?>
                    </select>
                    <button type="submit" class="btn btn-sm btn-secondary">Save</button>
                  </div>
                </form>
              </td>
              <td>
                <div class="actions-cell">
                  <a href="report_details.php?id=<?= (int)$row['case_id'] ?>" class="btn btn-sm btn-primary">View</a>
                  <form method="post" onsubmit="return confirm('Delete Report #<?= (int)$row['case_id'] ?>? This cannot be undone.');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="case_id" value="<?= (int)$row['case_id'] ?>">
                    <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                  </form>
                </div>
              </td>
            </tr>
          <?php endforeach; ?>
        <?php endif; ?>
      </tbody>
    </table>
  </div>
</div>
<?php renderAdminFooter(); ?>
