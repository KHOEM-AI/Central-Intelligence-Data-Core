"""todo: a tiny task list stored in SQLite (standard library only).

    python3 todo.py add "Buy milk"
    python3 todo.py list [--all]
    python3 todo.py done ID
    python3 todo.py rm ID

The database path comes from --db or the TODO_DB environment variable
(default: ./todo.db).
"""
import argparse
import os
import sqlite3
import sys
from pathlib import Path

SCHEMA = Path(__file__).with_name("schema.sql")
SCHEMA_VERSION = 1


class TodoError(Exception):
    """A user-facing error (bad id, empty title, ...)."""


def connect(path=":memory:"):
    db = sqlite3.connect(path)
    db.execute("PRAGMA foreign_keys = ON")
    version = db.execute("PRAGMA user_version").fetchone()[0]
    if version == 0:
        db.executescript(SCHEMA.read_text(encoding="utf-8"))
        db.execute("PRAGMA user_version = %d" % SCHEMA_VERSION)
        db.commit()
    elif version != SCHEMA_VERSION:
        db.close()
        raise TodoError("unsupported database version %d" % version)
    return db


def add(db, title):
    title = (title or "").strip()
    if not title:
        raise TodoError("title must not be empty")
    cur = db.execute("INSERT INTO tasks (title) VALUES (?)", (title,))
    db.commit()
    return cur.lastrowid


def list_tasks(db, include_done=False):
    sql = "SELECT id, title, done FROM tasks"
    if not include_done:
        sql += " WHERE done = 0"
    return db.execute(sql + " ORDER BY id").fetchall()


def mark_done(db, task_id):
    cur = db.execute("UPDATE tasks SET done = 1 WHERE id = ?", (task_id,))
    db.commit()
    if cur.rowcount == 0:
        raise TodoError("no task with id %d" % task_id)


def remove(db, task_id):
    cur = db.execute("DELETE FROM tasks WHERE id = ?", (task_id,))
    db.commit()
    if cur.rowcount == 0:
        raise TodoError("no task with id %d" % task_id)


def build_parser():
    p = argparse.ArgumentParser(prog="todo", description="A tiny SQLite task list.")
    p.add_argument("--db", default=os.environ.get("TODO_DB", "todo.db"),
                   help="database file (default: $TODO_DB or ./todo.db)")
    sub = p.add_subparsers(dest="cmd", required=True)
    a = sub.add_parser("add", help="add a task")
    a.add_argument("title")
    l = sub.add_parser("list", help="list open tasks")
    l.add_argument("--all", action="store_true", help="include finished tasks")
    d = sub.add_parser("done", help="mark a task finished")
    d.add_argument("id", type=int)
    r = sub.add_parser("rm", help="delete a task")
    r.add_argument("id", type=int)
    return p


def main(argv=None, out=None):
    out = out or sys.stdout
    args = build_parser().parse_args(argv)  # exits with status 2 on bad usage
    try:
        db = connect(args.db)
        try:
            if args.cmd == "add":
                print("added #%d" % add(db, args.title), file=out)
            elif args.cmd == "list":
                for task_id, title, done in list_tasks(db, args.all):
                    print("%d [%s] %s" % (task_id, "x" if done else " ", title), file=out)
            elif args.cmd == "done":
                mark_done(db, args.id)
            elif args.cmd == "rm":
                remove(db, args.id)
        finally:
            db.close()
    except (TodoError, sqlite3.Error) as exc:
        print("error: %s" % exc, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
