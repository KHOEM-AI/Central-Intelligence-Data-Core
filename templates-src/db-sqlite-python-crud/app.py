import sqlite3
from pathlib import Path


def connect(path=":memory:"):
    db = sqlite3.connect(path)
    db.executescript((Path(__file__).parent / "schema.sql").read_text())
    return db


def add(db, body):
    cur = db.execute("INSERT INTO notes (body) VALUES (?)", (body,))
    db.commit()
    return cur.lastrowid


def all_notes(db):
    return db.execute("SELECT id, body FROM notes ORDER BY id").fetchall()


if __name__ == "__main__":
    db = connect()
    add(db, "Hello, KHOEM")
    print(all_notes(db))
