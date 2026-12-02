from pathlib import Path

SQL = Path(__file__).resolve().parents[1] / "migrations/V1__init.sql"

def test_initial_migration_creates_users_table():
    sql = " ".join(SQL.read_text().lower().split())
    assert "create table users" in sql
    assert "bigserial primary key" in sql
    assert "email text not null unique" in sql
    assert "name text not null" in sql

def test_initial_migration_creates_created_at_index():
    sql = " ".join(SQL.read_text().lower().split())
    assert "created_at timestamptz" in sql
    assert "create index idx_users_created_at on users (created_at)" in sql
