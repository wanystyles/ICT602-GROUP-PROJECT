<?php
declare(strict_types=1);

require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/layout.php';
require_once dirname(__DIR__) . '/config/database.php';

requireAdminLogin();

$pdo = getDbConnection();
$flashSuccess = '';
$flashError = '';

if (($_SERVER['REQUEST_METHOD'] ?? '') === 'POST') {
    $action = (string)($_POST['action'] ?? '');

    try {
        if ($action === 'add') {
            $name = trim((string)($_POST['name'] ?? ''));
            $phone = trim((string)($_POST['phone'] ?? ''));
            $address = trim((string)($_POST['address'] ?? ''));
            $hours = trim((string)($_POST['operating_hours'] ?? '09:00 AM - 06:00 PM'));
            $lat = trim((string)($_POST['latitude'] ?? '')) !== '' ? (float)$_POST['latitude'] : null;
            $lng = trim((string)($_POST['longitude'] ?? '')) !== '' ? (float)$_POST['longitude'] : null;

            if ($name === '' || $address === '') {
                $flashError = 'Shelter name and address are required.';
            } else {
                $stmt = $pdo->prepare(
                    'INSERT INTO shelters (name, phone, address, operating_hours, latitude, longitude)
                     VALUES (:name, :phone, :address, :hours, :lat, :lng)'
                );
                $stmt->execute([
                    ':name' => $name,
                    ':phone' => $phone,
                    ':address' => $address,
                    ':hours' => $hours,
                    ':lat' => $lat,
                    ':lng' => $lng,
                ]);
                $flashSuccess = "Shelter \"{$name}\" added successfully.";
            }
        } elseif ($action === 'delete') {
            $shelterId = (int)($_POST['shelter_id'] ?? 0);
            if ($shelterId > 0) {
                $pdo->prepare('DELETE FROM shelters WHERE shelter_id = :id')->execute([':id' => $shelterId]);
                $flashSuccess = 'Shelter record deleted.';
            }
        }
    } catch (Throwable $e) {
        $flashError = 'Operation failed: ' . $e->getMessage();
    }
}

$shelters = $pdo->query('SELECT * FROM shelters ORDER BY shelter_id DESC')->fetchAll();

renderAdminHeader('Shelter & Rescue Centers', 'shelters');
?>
<div class="page-header">
  <div>
    <h1>Shelter &amp; Rescue Information</h1>
    <p class="subtitle">Manage partner animal shelters and emergency rescue contact points.</p>
  </div>
</div>

<?php if ($flashSuccess !== ''): ?>
  <div class="alert alert-success"><?= e($flashSuccess) ?></div>
<?php endif; ?>
<?php if ($flashError !== ''): ?>
  <div class="alert alert-error"><?= e($flashError) ?></div>
<?php endif; ?>

<div class="card">
  <h2 style="font-size: 17px; color: #004D40; margin-bottom: 14px;">Add Shelter / Rescue Center</h2>
  <form method="post">
    <input type="hidden" name="action" value="add">
    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 12px; margin-bottom: 14px;">
      <div class="form-group">
        <label for="name">Shelter Name</label>
        <input id="name" name="name" type="text" placeholder="e.g. Safe Paws Sanctuary" required>
      </div>
      <div class="form-group">
        <label for="phone">Contact Phone</label>
        <input id="phone" name="phone" type="text" placeholder="+60 6-xxx xxxx">
      </div>
      <div class="form-group">
        <label for="operating_hours">Operating Hours</label>
        <input id="operating_hours" name="operating_hours" type="text" value="09:00 AM - 06:00 PM">
      </div>
      <div class="form-group">
        <label for="latitude">Latitude (Optional)</label>
        <input id="latitude" name="latitude" type="number" step="0.000001" placeholder="2.3125">
      </div>
      <div class="form-group">
        <label for="longitude">Longitude (Optional)</label>
        <input id="longitude" name="longitude" type="number" step="0.000001" placeholder="102.3240">
      </div>
    </div>
    <div class="form-group" style="margin-bottom: 14px;">
      <label for="address">Full Address</label>
      <input id="address" name="address" type="text" placeholder="Street, postcode, city, state" required>
    </div>
    <button type="submit" class="btn btn-primary">+ Add Shelter</button>
  </form>
</div>

<div class="card">
  <h2 style="font-size: 17px; color: #004D40; margin-bottom: 14px;">Registered Shelters (<?= count($shelters) ?>)</h2>
  <div class="table-wrap">
    <table>
      <thead>
        <tr>
          <th>ID</th>
          <th>Shelter Name</th>
          <th>Phone</th>
          <th>Address</th>
          <th>Hours</th>
          <th>Coordinates</th>
          <th>Action</th>
        </tr>
      </thead>
      <tbody>
        <?php if (empty($shelters)): ?>
          <tr>
            <td colspan="7" style="text-align: center; padding: 24px; color: #666;">No shelters registered yet.</td>
          </tr>
        <?php else: ?>
          <?php foreach ($shelters as $s): ?>
            <tr>
              <td>#<?= (int)$s['shelter_id'] ?></td>
              <td><strong><?= e((string)$s['name']) ?></strong></td>
              <td><?= e((string)$s['phone']) ?></td>
              <td><?= e((string)$s['address']) ?></td>
              <td><?= e((string)$s['operating_hours']) ?></td>
              <td style="font-family: monospace; font-size: 12px;">
                <?= $s['latitude'] !== null ? number_format((float)$s['latitude'], 4) . ', ' . number_format((float)$s['longitude'], 4) : '—' ?>
              </td>
              <td>
                <form method="post" onsubmit="return confirm('Delete this shelter record?');">
                  <input type="hidden" name="action" value="delete">
                  <input type="hidden" name="shelter_id" value="<?= (int)$s['shelter_id'] ?>">
                  <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                </form>
              </td>
            </tr>
          <?php endforeach; ?>
        <?php endif; ?>
      </tbody>
    </table>
  </div>
</div>
<?php renderAdminFooter(); ?>
