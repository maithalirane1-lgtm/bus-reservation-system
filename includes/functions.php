<?php
declare(strict_types=1);
date_default_timezone_set('Asia/Kolkata');
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_set_cookie_params(['httponly'=>true, 'samesite'=>'Lax', 'secure'=>!empty($_SERVER['HTTPS'])]);
    session_start();
}
require_once __DIR__ . '/../config/database.php';
function e(mixed $v): string { return htmlspecialchars((string)$v, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function csrf_token(): string { return $_SESSION['csrf'] ??= bin2hex(random_bytes(32)); }
function csrf_check(): void {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && !hash_equals($_SESSION['csrf'] ?? '', $_POST['csrf'] ?? '')) {
        http_response_code(419); exit('Form expired. Go back, reload and try again.');
    }
}
function require_login(): void { if (empty($_SESSION['user'])) { header('Location: /bus-reservation-system/login.php'); exit; } }
function require_admin(): void { require_login(); if ($_SESSION['user']['role'] !== 'admin') { http_response_code(403); exit('Admin access required.'); } }
function flash(string $message, string $kind='info'): void { $_SESSION['flash']=['message'=>$message,'kind'=>$kind]; }
function go(string $path): void { header('Location: '.$path); exit; }
function booked_seats(PDO $db, int $scheduleId): array {
    $q=$db->prepare('SELECT bs.seat_id FROM booking_seats bs JOIN bookings b ON b.id=bs.booking_id WHERE bs.schedule_id=? AND b.status="confirmed"');
    $q->execute([$scheduleId]); return array_map('intval', array_column($q->fetchAll(),'seat_id'));
}
function booking_code(): string { return 'RN'.date('ymd').strtoupper(bin2hex(random_bytes(4))); }
function page_start(string $title): void {
    $user=$_SESSION['user'] ?? null; $message=$_SESSION['flash'] ?? null; unset($_SESSION['flash']);
    echo '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>'.e($title).' | RouteNest</title><link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet"><link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" rel="stylesheet"><link href="/bus-reservation-system/assets/css/style.css" rel="stylesheet">'.(str_contains($_SERVER['SCRIPT_NAME']??'','/admin/')?'<link href="/bus-reservation-system/assets/css/admin.css" rel="stylesheet">':'').'</head><body><nav class="navbar navbar-expand-lg navbar-dark site-nav"><div class="container"><a class="navbar-brand fw-bold" href="/bus-reservation-system/"><i class="fa-solid fa-bus-simple me-2"></i>RouteNest</a><button class="navbar-toggler" data-bs-toggle="collapse" data-bs-target="#nav"><span class="navbar-toggler-icon"></span></button><div class="collapse navbar-collapse" id="nav"><div class="navbar-nav ms-auto"><a class="nav-link" href="/bus-reservation-system/">Home</a><a class="nav-link" href="/bus-reservation-system/about.php">About</a><a class="nav-link" href="/bus-reservation-system/contact.php">Contact</a>';
    if ($user) { echo '<a class="nav-link" href="/bus-reservation-system/customer/my_bookings.php">My bookings</a><a class="nav-link" href="/bus-reservation-system/customer/payment_history.php">Payments</a><a class="nav-link" href="/bus-reservation-system/customer/profile.php">Profile</a><form class="d-inline" method="post" action="/bus-reservation-system/logout.php"><input type="hidden" name="csrf" value="'.e(csrf_token()).'"><button class="nav-link btn btn-link text-white">Logout</button></form>'; }
    else echo '<a class="nav-link" href="/bus-reservation-system/login.php">Login</a><a class="btn btn-orange ms-lg-2" href="/bus-reservation-system/register.php">Join RouteNest</a>';
    echo '</div></div></div></nav><main class="container py-4">';
    if ($message) echo '<div class="alert alert-'.e($message['kind']).'">'.e($message['message']).'</div>';
}
function page_end(): void { echo '</main><footer class="footer mt-5"><div class="container py-4 d-flex justify-content-between flex-wrap"><span>© '.date('Y').' RouteNest · College DBMS project</span><a href="/bus-reservation-system/admin/login.php">Admin</a></div></footer><script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script><script src="/bus-reservation-system/assets/js/app.js"></script></body></html>'; }
