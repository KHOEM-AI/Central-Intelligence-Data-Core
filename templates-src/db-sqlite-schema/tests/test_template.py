import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def test_schema_and_seed_execute_with_foreign_keys():
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys = ON")
    db.executescript((ROOT / "schema.sql").read_text())
    db.executescript((ROOT / "seed.sql").read_text())

    user = db.execute("SELECT email, name FROM users").fetchone()
    note = db.execute("SELECT user_id, body FROM notes").fetchone()
    assert user == ("demo@example.com", "Demo")
    assert note == (1, "First note")
    assert db.execute("PRAGMA foreign_keys").fetchone()[0] == 1
    db.close()

def test_foreign_key_cascade_deletes_notes():
    db = sqlite3.connect(":memory:")
    db.execute("PRAGMA foreign_keys = ON")
    db.executescript((ROOT / "schema.sql").read_text())
    db.execute("INSERT INTO users (email, name) VALUES (?, ?)", ("a@example.com", "A"))
    user_id = db.execute("SELECT id FROM users").fetchone()[0]
    db.execute("INSERT INTO notes (user_id, body) VALUES (?, ?)", (user_id, "test"))
    db.execute("DELETE FROM users WHERE id = ?", (user_id,))
    assert db.execute("SELECT COUNT(*) FROM notes").fetchone()[0] == 0
    db.close()
