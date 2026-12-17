<?php
declare(strict_types=1);

/**
 * Paw Rescue - Database Configuration (MySQL / XAMPP / cPanel)
 * Update the credentials below if deploying to a remote web host.
 */
const DB_HOST = '127.0.0.1';
const DB_PORT = '3306';
const DB_NAME = 'paw_rescue';
const DB_USER = 'root';
const DB_PASS = '';

function getDbConnection(): PDO
{
    static $pdo = null;
    if ($pdo instanceof PDO) {
        return $pdo;
    }

    $dsn = sprintf(
        'mysql:host=%s;port=%s;dbname=%s;charset=utf8mb4',
        DB_HOST,
        DB_PORT,
        DB_NAME
    );

    $pdo = new PDO($dsn, DB_USER, DB_PASS, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);

    return $pdo;
}

/**
 * Returns the root public URL of the Paw Rescue server directory
 * (e.g. http://127.0.0.1/paw_rescue).
 */
function getServerBaseUrl(): string
{
    $isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
        || (($_SERVER['SERVER_PORT'] ?? '') === '443');
    $scheme = $isHttps ? 'https' : 'http';
    $host = $_SERVER['HTTP_HOST'] ?? '127.0.0.1';
    $scriptName = str_replace('\\', '/', $_SERVER['SCRIPT_NAME'] ?? '');

    // Strip /api/... or /admin/... to find server root path
    $basePath = preg_replace('#/(api|admin)/[^/]*$#', '', $scriptName);
    $basePath = rtrim((string)$basePath, '/');

    return $scheme . '://' . $host . $basePath;
}

function buildPhotoUrl(?string $photoPath): ?string
{
    if ($photoPath === null || trim($photoPath) === '') {
        return null;
    }
    if (preg_match('#^https?://#i', $photoPath)) {
        return $photoPath;
    }
    return getServerBaseUrl() . '/' . ltrim($photoPath, '/');
}

function getUploadsDirectory(): string
{
    $dir = dirname(__DIR__) . DIRECTORY_SEPARATOR . 'uploads';
    if (!is_dir($dir)) {
        mkdir($dir, 0775, true);
    }
    return $dir;
}

/**
 * Saves an uploaded image from either $_FILES['photo'] or base64 data.
 * Returns relative path like "uploads/case_xxx.jpg" or null if no photo provided.
 */
function saveUploadedPhoto(?array $fileField, ?string $base64Data = null, ?string $originalName = null): ?string
{
    $allowedExtensions = ['jpg', 'jpeg', 'png', 'webp', 'gif'];
    $uploadsDir = getUploadsDirectory();

    // 1. Standard multipart upload ($_FILES['photo'])
    if ($fileField !== null && ($fileField['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_OK) {
        $ext = strtolower(pathinfo((string)($fileField['name'] ?? 'photo.jpg'), PATHINFO_EXTENSION));
        if (!in_array($ext, $allowedExtensions, true)) {
            throw new RuntimeException('Unsupported image format. Allowed: JPG, PNG, WEBP, GIF.');
        }

        $filename = 'case_' . date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.' . $ext;
        $targetPath = $uploadsDir . DIRECTORY_SEPARATOR . $filename;

        if (!move_uploaded_file((string)$fileField['tmp_name'], $targetPath)) {
            throw new RuntimeException('Failed to save uploaded photo.');
        }

        return 'uploads/' . $filename;
    }

    // 2. Base64 image upload (works smoothly from Flutter Web & JSON clients)
    if ($base64Data !== null && trim($base64Data) !== '') {
        $cleanBase64 = $base64Data;
        $ext = 'jpg';

        if (preg_match('#^data:image/(\w+);base64,#i', $cleanBase64, $matches)) {
            $ext = strtolower($matches[1]);
            $cleanBase64 = substr($cleanBase64, strpos($cleanBase64, ',') + 1);
        } elseif ($originalName !== null) {
            $candidateExt = strtolower(pathinfo($originalName, PATHINFO_EXTENSION));
            if (in_array($candidateExt, $allowedExtensions, true)) {
                $ext = $candidateExt;
            }
        }

        if ($ext === 'jpeg') {
            $ext = 'jpg';
        }
        if (!in_array($ext, $allowedExtensions, true)) {
            $ext = 'jpg';
        }

        $binary = base64_decode($cleanBase64, true);
        if ($binary === false) {
            throw new RuntimeException('Invalid base64 image data.');
        }

        $filename = 'case_' . date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.' . $ext;
        $targetPath = $uploadsDir . DIRECTORY_SEPARATOR . $filename;

        if (file_put_contents($targetPath, $binary) === false) {
            throw new RuntimeException('Failed to write photo file.');
        }

        return 'uploads/' . $filename;
    }

    return null;
}

function deletePhotoFile(?string $photoPath): void
{
    if ($photoPath === null || trim($photoPath) === '') {
        return;
    }
    $fullPath = dirname(__DIR__) . DIRECTORY_SEPARATOR . ltrim(str_replace('/', DIRECTORY_SEPARATOR, $photoPath), DIRECTORY_SEPARATOR);
    if (is_file($fullPath)) {
        @unlink($fullPath);
    }
}

function getUserStats(PDO $pdo, int $userId, string $username): array
{
    $stmt = $pdo->prepare(
        "SELECT
            COUNT(*) AS total_reports,
            SUM(CASE WHEN status = 'Rescued' THEN 1 ELSE 0 END) AS animals_rescued
         FROM animal_cases
         WHERE user_id = :user_id OR username = :username"
    );
    $stmt->execute([
        ':user_id' => $userId,
        ':username' => $username,
    ]);
    $row = $stmt->fetch();

    return [
        'total_reports' => (int)($row['total_reports'] ?? 0),
        'animals_rescued' => (int)($row['animals_rescued'] ?? 0),
    ];
}
