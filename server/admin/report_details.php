<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/layout.php';
require_once dirname(__DIR__) . '/config/database.php';

requireAdminLogin();

$pdo = getDbConnection();
$caseId = (int)($_GET['id'] ?? $_POST['case_id'] ?? 0);

if ($caseId <= 0) {
    header('Location: reports.php');
    exit;
}

$flashSuccess = !empty($_GET['created']) ? 'New animal case report created successfully.' : '';
$flashError = '';

$stmt = $pdo->prepare('SELECT * FROM animal_cases WHERE case_id = :id LIMIT 1');
$stmt->execute([':id' => $caseId]);
$report = $stmt->fetch();

if (!$report) {
    header('Location: reports.php');
    exit;
}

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

if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    $action = (string)($_POST['action'] ?? 'update');

    try {
        if ($action === 'delete') {
            $pdo->prepare('DELETE FROM animal_cases WHERE case_id = :id')->execute([':id' => $caseId]);
            deletePhotoFile($report['photo_path'] !== null ? (string)$report['photo_path'] : null);
            header('Location: reports.php');
            exit;
        }

        $animalType = trim((string)($_POST['animal_type'] ?? $report['animal_type']));
        $caseCategory = trim((string)($_POST['case_category'] ?? $report['case_category']));
        $description = trim((string)($_POST['description'] ?? $report['description']));
        $latitude = (float)($_POST['latitude'] ?? $report['latitude']);
        $longitude = (float)($_POST['longitude'] ?? $report['longitude']);
        $status = trim((string)($_POST['status'] ?? $report['status']));

        $photoPath = $report['photo_path'] !== null ? (string)$report['photo_path'] : null;
        $newPhoto = saveUploadedPhoto($_FILES['photo'] ?? null);
        if ($newPhoto !== null) {
            deletePhotoFile($photoPath);
            $photoPath = $newPhoto;
        }

        $update = $pdo->prepare(
            'UPDATE animal_cases
             SET animal_type = :animal_type,
                 case_category = :case_category,
                 description = :description,
                 latitude = :latitude,
                 longitude = :longitude,
                 status = :status,
                 photo_path = :photo_path
             WHERE case_id = :id'
        );
        $update->execute([
            ':animal_type' => $animalType,
            ':case_category' => $caseCategory,
            ':description' => $description,
            ':latitude' => $latitude,
            ':longitude' => $longitude,
            ':status' => in_array($status, $statuses, true) ? $status : 'New',
            ':photo_path' => $photoPath,
            ':id' => $caseId,
        ]);

        // Refresh record
        $stmt->execute([':id' => $caseId]);
        $report = $stmt->fetch();
        $flashSuccess = 'Changes saved to database and reflected on the mobile map.';
    } catch (Throwable $e) {
        $flashError = 'Update failed: ' . $e->getMessage();
    }
}

$photoUrl = $report['photo_path'] ? '../' . ltrim((string)$report['photo_path'], '/') : null;
$osmUrl = sprintf(
    'https://www.openstreetmap.org/?mlat=%s&mlon=%s#map=16/%s/%s',
    rawurlencode((string)$report['latitude']),
    rawurlencode((string)$report['longitude']),
    rawurlencode((string)$report['latitude']),
    rawurlencode((string)$report['longitude'])
);

renderAdminHeader("Report #{$caseId}", 'reports');
?>
<div class="page-header">
  <div>
    <h1>Report #<?= (int)$report['case_id'] ?></h1>
    <p class="subtitle">
      Submitted by <strong><?= e((string)$report['reporter_name']) ?></strong> (@<?= e((string)$report['username']) ?>)
      on <?= e(date('d/m/Y H:i', strtotime((string)$report['reported_at']))) ?>
    </p>
  </div>
  <div style="display: flex; gap: 8px;">
    <a href="reports.php" class="btn btn-secondary">&larr; Back to Reports</a>
  </div>
</div>

<?php if ($flashSuccess !== ''): ?>
  <div class="alert alert-success"><?= e($flashSuccess) ?></div>
<?php endif; ?>
<?php if ($flashError !== ''): ?>
  <div class="alert alert-error"><?= e($flashError) ?></div>
<?php endif; ?>

<div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 20px;">
  <!-- Left: Details & Photo -->
  <div class="card">
    <h2 style="font-size: 17px; color: #004D40; margin-bottom: 14px;">Evidence &amp; Submission Metadata</h2>

    <div style="margin-bottom: 16px;">
      <?php if ($photoUrl): ?>
        <img src="<?= e($photoUrl) ?>" alt="Case Photo"
             style="width: 100%; max-height: 320px; object-fit: cover; border-radius: 12px; border: 1px solid #DCE6E5;">
      <?php else: ?>
        <div style="height: 200px; border-radius: 12px; background: #F1F5F6; color: #78909C; display: flex; align-items: center; justify-content: center; font-weight: 600;">
          No Photo Uploaded for This Report
        </div>
      <?php endif; ?>
    </div>

    <table>
      <tr>
        <th style="width: 145px;">Current Status</th>
        <td><span class="badge <?= statusBadgeClass((string)$report['status']) ?>"><?= e((string)$report['status']) ?></span></td>
      </tr>
      <tr>
        <th>Reported By</th>
        <td><?= e((string)$report['reporter_name']) ?> (@<?= e((string)$report['username']) ?>)</td>
      </tr>
      <tr>
        <th>Date &amp; Time</th>
        <td><?= e(date('d/m/Y H:i:s', strtotime((string)$report['reported_at']))) ?></td>
      </tr>
      <tr>
        <th>Coordinates</th>
        <td>
          <code><?= number_format((float)$report['latitude'], 6) ?>, <?= number_format((float)$report['longitude'], 6) ?></code>
          &nbsp;<a href="<?= e($osmUrl) ?>" target="_blank" rel="noopener">Open on Map &nearr;</a>
        </td>
      </tr>
      <tr>
        <th>User-Agent</th>
        <td style="font-size: 12.5px; color: #555;"><?= e((string)$report['user_agent']) ?></td>
      </tr>
    </table>
  </div>

  <!-- Right: Edit Form + Delete -->
  <div class="card">
    <h2 style="font-size: 17px; color: #004D40; margin-bottom: 14px;">Edit Case Record &amp; Status</h2>

    <form method="post" enctype="multipart/form-data">
      <input type="hidden" name="action" value="update">
      <input type="hidden" name="case_id" value="<?= (int)$report['case_id'] ?>">

      <div class="form-group" style="margin-bottom: 12px;">
        <label for="status">Rescue Status</label>
        <select id="status" name="status">
          <?php foreach ($statuses as $st): ?>
            <option value="<?= e($st) ?>" <?= $report['status'] === $st ? 'selected' : '' ?>><?= e($st) ?></option>
          <?php endforeach; ?>
        </select>
      </div>

      <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px;">
        <div class="form-group">
          <label for="animal_type">Animal Type</label>
          <select id="animal_type" name="animal_type">
            <?php foreach ($animalTypes as $type): ?>
              <option value="<?= e($type) ?>" <?= $report['animal_type'] === $type ? 'selected' : '' ?>><?= e($type) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
        <div class="form-group">
          <label for="case_category">Case Category</label>
          <select id="case_category" name="case_category">
            <?php foreach ($categories as $cat): ?>
              <option value="<?= e($cat) ?>" <?= $report['case_category'] === $cat ? 'selected' : '' ?>><?= e($cat) ?></option>
            <?php endforeach; ?>
          </select>
        </div>
      </div>

      <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px;">
        <div class="form-group">
          <label for="latitude">Latitude</label>
          <input id="latitude" name="latitude" type="number" step="0.000001" value="<?= e((string)$report['latitude']) ?>" required>
        </div>
        <div class="form-group">
          <label for="longitude">Longitude</label>
          <input id="longitude" name="longitude" type="number" step="0.000001" value="<?= e((string)$report['longitude']) ?>" required>
        </div>
      </div>

      <div class="form-group" style="margin-bottom: 12px;">
        <label for="description">Description</label>
        <textarea id="description" name="description" required><?= e((string)$report['description']) ?></textarea>
      </div>

      <div class="form-group" style="margin-bottom: 18px;">
        <label for="photo">Replace Photo (Optional)</label>
        <input id="photo" name="photo" type="file" accept="image/*">
      </div>

      <div style="display: flex; gap: 10px; justify-content: space-between; flex-wrap: wrap;">
        <button type="submit" class="btn btn-primary">Save Changes</button>
      </div>
    </form>

    <hr style="border: none; border-top: 1px solid #DCE6E5; margin: 20px 0;">

    <form method="post" onsubmit="return confirm('Permanently delete Report #<?= (int)$report['case_id'] ?>?');">
      <input type="hidden" name="action" value="delete">
      <input type="hidden" name="case_id" value="<?= (int)$report['case_id'] ?>">
      <button type="submit" class="btn btn-danger">Delete This Report</button>
    </form>
  </div>
</div>
<?php renderAdminFooter(); ?>
