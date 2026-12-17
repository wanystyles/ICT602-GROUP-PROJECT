<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/layout.php';
require_once dirname(__DIR__) . '/config/database.php';

requireAdminLogin();

$pdo = getDbConnection();
$error = '';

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
    $reporterName = trim((string)($_POST['reporter_name'] ?? ''));
    $username = strtolower(trim((string)($_POST['username'] ?? 'admin')));
    $animalType = trim((string)($_POST['animal_type'] ?? 'Dog'));
    $caseCategory = trim((string)($_POST['case_category'] ?? 'Injured Stray'));
    $description = trim((string)($_POST['description'] ?? ''));
    $latitude = (float)($_POST['latitude'] ?? 2.3115);
    $longitude = (float)($_POST['longitude'] ?? 102.3218);
    $status = trim((string)($_POST['status'] ?? 'New'));
    $userAgent = substr((string)($_SERVER['HTTP_USER_AGENT'] ?? 'Admin Web Panel'), 0, 250);

    if ($reporterName === '' || $description === '') {
        $error = 'Reporter name and description are required.';
    } else {
        try {
            $photoPath = saveUploadedPhoto($_FILES['photo'] ?? null);
            $stmt = $pdo->prepare(
                'INSERT INTO animal_cases
                    (user_id, username, reporter_name, animal_type, case_category, description,
                     photo_path, latitude, longitude, status, user_agent, reported_at)
                 VALUES
                    (:user_id, :username, :reporter_name, :animal_type, :case_category, :description,
                     :photo_path, :latitude, :longitude, :status, :user_agent, NOW())'
            );
            $stmt->execute([
                ':user_id' => $_SESSION['paw_admin_id'] ?? null,
                ':username' => $username !== '' ? $username : 'admin',
                ':reporter_name' => $reporterName,
                ':animal_type' => $animalType,
                ':case_category' => $caseCategory,
                ':description' => $description,
                ':photo_path' => $photoPath,
                ':latitude' => $latitude,
                ':longitude' => $longitude,
                ':status' => in_array($status, $statuses, true) ? $status : 'New',
                ':user_agent' => $userAgent,
            ]);

            $newId = (int)$pdo->lastInsertId();
            header("Location: report_details.php?id={$newId}&created=1");
            exit;
        } catch (Throwable $e) {
            $error = 'Failed to create report: ' . $e->getMessage();
        }
    }
}

renderAdminHeader('Add Animal Case', 'create');
?>
<div class="page-header">
  <div>
    <h1>Add New Animal Case</h1>
    <p class="subtitle">Create an animal case record manually from the Admin Panel (immediately synced to the mobile map).</p>
  </div>
  <a href="reports.php" class="btn btn-secondary">&larr; Back to Reports</a>
</div>

<?php if ($error !== ''): ?>
  <div class="alert alert-error"><?= e($error) ?></div>
<?php endif; ?>

<div class="card" style="max-width: 780px;">
  <form method="post" enctype="multipart/form-data">
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(240px, 1fr)); gap: 14px; margin-bottom: 14px;">
      <div class="form-group">
        <label for="reporter_name">Reporter Full Name</label>
        <input id="reporter_name" name="reporter_name" type="text" value="<?= e($_POST['reporter_name'] ?? ($_SESSION['paw_admin_name'] ?? 'Admin')) ?>" required>
      </div>
      <div class="form-group">
        <label for="username">Reporter Username</label>
        <input id="username" name="username" type="text" value="<?= e($_POST['username'] ?? ($_SESSION['paw_admin_username'] ?? 'admin')) ?>" required>
      </div>
      <div class="form-group">
        <label for="animal_type">Animal Type</label>
        <select id="animal_type" name="animal_type">
          <?php foreach ($animalTypes as $type): ?>
            <option value="<?= e($type) ?>"><?= e($type) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
      <div class="form-group">
        <label for="case_category">Case Category</label>
        <select id="case_category" name="case_category">
          <?php foreach ($categories as $cat): ?>
            <option value="<?= e($cat) ?>"><?= e($cat) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
      <div class="form-group">
        <label for="latitude">GPS Latitude</label>
        <input id="latitude" name="latitude" type="number" step="0.000001" value="<?= e($_POST['latitude'] ?? '2.3115') ?>" required>
      </div>
      <div class="form-group">
        <label for="longitude">GPS Longitude</label>
        <input id="longitude" name="longitude" type="number" step="0.000001" value="<?= e($_POST['longitude'] ?? '102.3218') ?>" required>
      </div>
      <div class="form-group">
        <label for="status">Initial Status</label>
        <select id="status" name="status">
          <?php foreach ($statuses as $st): ?>
            <option value="<?= e($st) ?>"><?= e($st) ?></option>
          <?php endforeach; ?>
        </select>
      </div>
      <div class="form-group">
        <label for="photo">Supporting Photo (Optional)</label>
        <input id="photo" name="photo" type="file" accept="image/*">
      </div>
    </div>

    <div class="form-group" style="margin-bottom: 18px;">
      <label for="description">Case Description</label>
      <textarea id="description" name="description" placeholder="Describe the animal's condition and exact location landmarks..." required><?= e($_POST['description'] ?? '') ?></textarea>
    </div>

    <div style="display: flex; gap: 10px;">
      <button type="submit" class="btn btn-primary">Create Animal Case</button>
      <a href="reports.php" class="btn btn-secondary">Cancel</a>
    </div>
  </form>
</div>
<?php renderAdminFooter(); ?>
