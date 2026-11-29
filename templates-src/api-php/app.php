<?php
declare(strict_types=1);

/** JSON-file note store with file locking (stateless PHP requests need shared storage). */
final class NoteStore
{
    public function __construct(private string $path)
    {
    }

    private function locked(callable $fn, bool $write): mixed
    {
        $fh = fopen($this->path, 'c+');
        if ($fh === false) {
            throw new RuntimeException('cannot open store');
        }
        try {
            flock($fh, $write ? LOCK_EX : LOCK_SH);
            $raw = stream_get_contents($fh);
            $data = ($raw === false || $raw === '')
                ? ['next' => 1, 'notes' => []]
                : json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
            $result = $fn($data);
            if ($write) {
                ftruncate($fh, 0);
                rewind($fh);
                fwrite($fh, json_encode($data, JSON_THROW_ON_ERROR));
                fflush($fh);
            }
            return $result;
        } finally {
            flock($fh, LOCK_UN);
            fclose($fh);
        }
    }

    public function all(): array
    {
        return $this->locked(fn (array $d) => array_values($d['notes']), false);
    }

    public function find(int $id): ?array
    {
        return $this->locked(fn (array $d) => $d['notes'][$id] ?? null, false);
    }

    public function create(string $title, string $body): array
    {
        return $this->locked(function (array &$d) use ($title, $body): array {
            $id = $d['next']++;
            $note = ['id' => $id, 'title' => $title, 'body' => $body];
            $d['notes'][$id] = $note;
            return $note;
        }, true);
    }

    public function delete(int $id): bool
    {
        return $this->locked(function (array &$d) use ($id): bool {
            if (!isset($d['notes'][$id])) {
                return false;
            }
            unset($d['notes'][$id]);
            return true;
        }, true);
    }
}

function textLength(string $s): int
{
    return function_exists('mb_strlen') ? mb_strlen($s) : strlen($s);
}

/** @return array{0: string, 1: string} [title, body]; throws InvalidArgumentException */
function validateNote(mixed $input): array
{
    if (!is_array($input) || ($input !== [] && array_is_list($input))) {
        throw new InvalidArgumentException('body must be a JSON object');
    }
    $title = isset($input['title']) && is_string($input['title']) ? trim($input['title']) : '';
    if (textLength($title) < 1 || textLength($title) > 100) {
        throw new InvalidArgumentException('title must be 1-100 characters');
    }
    $body = $input['body'] ?? '';
    if (!is_string($body) || textLength($body) > 1000) {
        throw new InvalidArgumentException('body must be a string of at most 1000 characters');
    }
    return [$title, $body];
}

/** @return array{0: int, 1: ?array} [status, JSON payload or null] */
function handle(string $method, string $path, string $rawBody, NoteStore $store): array
{
    $notAllowed = [405, ['error' => 'method not allowed']];

    if ($path === '/health') {
        return $method === 'GET' ? [200, ['ok' => true]] : $notAllowed;
    }

    if ($path === '/notes') {
        if ($method === 'GET') {
            return [200, $store->all()];
        }
        if ($method !== 'POST') {
            return $notAllowed;
        }
        try {
            $input = json_decode($rawBody, true, 512, JSON_THROW_ON_ERROR);
        } catch (JsonException) {
            return [400, ['error' => 'invalid JSON body']];
        }
        try {
            [$title, $body] = validateNote($input);
        } catch (InvalidArgumentException $e) {
            return [400, ['error' => $e->getMessage()]];
        }
        return [201, $store->create($title, $body)];
    }

    if (preg_match('#^/notes/(\d+)$#', $path, $m) === 1) {
        $id = (int) $m[1];
        if ($method === 'GET') {
            $note = $store->find($id);
            return $note === null ? [404, ['error' => 'note not found']] : [200, $note];
        }
        if ($method === 'DELETE') {
            return $store->delete($id) ? [204, null] : [404, ['error' => 'note not found']];
        }
        return $notAllowed;
    }

    return [404, ['error' => 'route not found']];
}
