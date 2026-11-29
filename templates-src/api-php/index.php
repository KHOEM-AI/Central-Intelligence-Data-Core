<?php
declare(strict_types=1);

require __DIR__ . '/app.php';

$store = new NoteStore(getenv('NOTES_FILE') ?: __DIR__ . '/notes.json');
$path = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';

try {
    [$status, $payload] = handle(
        $_SERVER['REQUEST_METHOD'] ?? 'GET',
        $path,
        (string) file_get_contents('php://input'),
        $store
    );
} catch (Throwable $e) {
    error_log((string) $e);
    [$status, $payload] = [500, ['error' => 'internal error']];
}

http_response_code($status);
if ($payload !== null) {
    header('Content-Type: application/json');
    echo json_encode($payload, JSON_UNESCAPED_UNICODE);
}
