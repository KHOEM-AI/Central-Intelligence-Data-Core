# Notes API (PHP)

A small REST API on PHP's built-in server, with validation, JSON errors and tests.
Requires PHP 8.1+. No Composer packages.

    php -d opcache.enable=0 -S 127.0.0.1:8000 index.php
    php test.php                      # run the tests

(`opcache.enable=0` avoids a lock-file error on Termux; it is harmless elsewhere.)

| Method | Path | Result |
|---|---|---|
| GET | `/health` | `200 {"ok":true}` |
| GET | `/notes` | `200` list of notes |
| POST | `/notes` | `201` note, or `400` if invalid |
| GET | `/notes/{id}` | `200` note, or `404` |
| DELETE | `/notes/{id}` | `204`, or `404` |

Layout: `app.php` has the store, validation and the `handle()` router (a plain
function, so tests call it without HTTP); `index.php` is the entry point.

PHP requests share no memory, so notes are kept in a JSON file (`notes.json`, or
`$NOTES_FILE`) guarded by `flock`. That is fine for a demo; use a real database
for anything serious.
