# __TITLE__

SQLite schema.

    sqlite3 app.db < schema.sql
    sqlite3 app.db < seed.sql
    sqlite3 app.db "SELECT * FROM notes;"

No sqlite3 CLI? `python3 -c "import sqlite3; c=sqlite3.connect('app.db'); c.executescript(open('schema.sql').read())"`
