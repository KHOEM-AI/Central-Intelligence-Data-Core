<?php
declare(strict_types=1);

require __DIR__ . '/app.php';

$file = tempnam(sys_get_temp_dir(), 'notes');
$store = new NoteStore($file);
$fails = 0;

function check(string $name, mixed $expected, mixed $actual): void
{
    global $fails;
    if ($expected === $actual) {
        echo "ok   $name\n";
    } else {
        echo "FAIL $name: expected " . json_encode($expected) . ' got ' . json_encode($actual) . "\n";
        $fails++;
    }
}

[$s, $b] = handle('GET', '/health', '', $store);
check('health', [200, ['ok' => true]], [$s, $b]);

[$s, $b] = handle('GET', '/notes', '', $store);
check('empty list', [200, []], [$s, $b]);

[$s, $b] = handle('POST', '/notes', '{"title":"  hello ","body":"world"}', $store);
check('create', [201, ['id' => 1, 'title' => 'hello', 'body' => 'world']], [$s, $b]);

[$s, $b] = handle('GET', '/notes/1', '', $store);
check('get', 200, $s);

check('persists across store instances', 1, count((new NoteStore($file))->all()));

foreach ([
    'empty object' => '{}',
    'empty title' => '{"title":""}',
    'blank title' => '{"title":"   "}',
    'body not a string' => '{"title":"x","body":5}',
    'title too long' => '{"title":"' . str_repeat('x', 101) . '"}',
    'a list' => '["x"]',
    'invalid json' => '{bad',
    'empty body' => '',
] as $name => $raw) {
    [$s] = handle('POST', '/notes', $raw, $store);
    check("400 for $name", 400, $s);
}

[$s] = handle('GET', '/notes/99', '', $store);
check('missing note is 404', 404, $s);
[$s] = handle('GET', '/nope', '', $store);
check('unknown route is 404', 404, $s);
[$s] = handle('PUT', '/notes', '', $store);
check('wrong method is 405', 405, $s);

[$s, $b] = handle('DELETE', '/notes/1', '', $store);
check('delete', [204, null], [$s, $b]);
[$s] = handle('DELETE', '/notes/1', '', $store);
check('delete twice is 404', 404, $s);

unlink($file);
if ($fails === 0) {
    echo "ok\n";
}
exit($fails === 0 ? 0 : 1);
