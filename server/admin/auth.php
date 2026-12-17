<?php
declare(strict_types=1);

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

function requireAdminLogin(): void
{
    if (empty($_SESSION['paw_admin_logged_in'])) {
        header('Location: login.php');
        exit;
    }
}

function e(?string $value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function statusBadgeClass(string $status): string
{
    return match ($status) {
        'New' => 'badge-new',
        'Rescue in Progress' => 'badge-progress',
        'Rescued' => 'badge-rescued',
        default => 'badge-default',
    };
}
