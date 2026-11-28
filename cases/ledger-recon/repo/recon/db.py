"""SQLite connection and migrations. Migrations are numbered .sql files applied in order, once each."""
from __future__ import annotations

import sqlite3
from pathlib import Path
from typing import List

from . import config


def connect(path) -> sqlite3.Connection:
    conn = sqlite3.connect(str(path))
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def migrate(conn: sqlite3.Connection, migrations_dir: Path = config.MIGRATIONS_DIR) -> List[str]:
    conn.execute("CREATE TABLE IF NOT EXISTS schema_migrations (name TEXT PRIMARY KEY)")
    done = {r[0] for r in conn.execute("SELECT name FROM schema_migrations")}
    applied: List[str] = []
    for f in sorted(Path(migrations_dir).glob("*.sql")):
        if f.name in done:
            continue
        conn.executescript(f.read_text())
        conn.execute("INSERT INTO schema_migrations(name) VALUES (?)", (f.name,))
        conn.commit()
        applied.append(f.name)
    return applied


def run_query(conn: sqlite3.Connection, name: str, queries_dir: Path = config.QUERIES_DIR):
    sql = (Path(queries_dir) / (name + ".sql")).read_text()
    return conn.execute(sql).fetchall()
