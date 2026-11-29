# todo (SQLite + Python)

A small task list backed by SQLite. Standard library only (Python 3.8+).

    python3 todo.py add "Buy milk"
    python3 todo.py list
    python3 todo.py done 1
    python3 todo.py list --all
    python3 todo.py rm 1
    python3 -m unittest -v          # run the tests

The database file comes from `--db` or `$TODO_DB` (default `./todo.db`).

Design notes:
- `schema.sql` holds the schema; `PRAGMA user_version` records the schema version
  so future migrations have somewhere to start.
- All SQL uses `?` placeholders (no string formatting) and `CHECK` constraints
  back up the validation in code.
- Exit codes: `0` ok, `1` runtime error (unknown id, empty title), `2` bad usage.
