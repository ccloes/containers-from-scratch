"""The captain's log: entries kept in a file (SQLite) or in a PostgreSQL database.

Which one is used depends only on the environment: set DATABASE_URL to get PostgreSQL.
"""

import os
import sqlite3
from contextlib import closing
from datetime import datetime, timezone
from pathlib import Path


class Unavailable(Exception):
    """The place where the log is kept cannot be reached."""


class Logbook:
    """What both kinds of log share. Subclasses say how to connect."""

    kind = ""
    placeholder = "?"
    create_table = ""
    errors = ()

    def connect(self):
        raise NotImplementedError

    def run(self, sql, values=()):
        """Run one statement and return its rows, if it has any."""
        try:
            with closing(self.connect()) as connection:
                cursor = connection.execute(sql, values)
                rows = cursor.fetchall() if cursor.description else []
                connection.commit()
                return rows
        except self.errors as problem:
            raise Unavailable(problem) from problem

    def add(self, author, message):
        now = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        mark = self.placeholder
        self.run(
            f"INSERT INTO entries (written_at, author, message) VALUES ({mark}, {mark}, {mark})",
            (now, author, message),
        )

    def entries(self, limit=20):
        """The newest entries first, as (written_at, author, message)."""
        return self.run(
            f"SELECT written_at, author, message FROM entries ORDER BY id DESC LIMIT {self.placeholder}",
            (limit,),
        )

    def summary(self):
        count, oldest = self.run("SELECT COUNT(*), MIN(written_at) FROM entries")[0]
        return {"storage": self.kind, "entries": count, "oldest_entry": oldest}


class FileLog(Logbook):
    kind = "sqlite"
    create_table = """CREATE TABLE IF NOT EXISTS entries (
        id INTEGER PRIMARY KEY, written_at TEXT NOT NULL, author TEXT NOT NULL, message TEXT NOT NULL)"""
    errors = (sqlite3.Error,)

    def __init__(self, folder):
        self.path = Path(folder) / "log.db"
        try:
            self.path.parent.mkdir(parents=True, exist_ok=True)
        except OSError as problem:
            raise Unavailable(problem) from problem
        self.run(self.create_table)

    def connect(self):
        return sqlite3.connect(self.path)


class PostgresLog(Logbook):
    kind = "postgres"
    placeholder = "%s"
    create_table = """CREATE TABLE IF NOT EXISTS entries (
        id SERIAL PRIMARY KEY, written_at TEXT NOT NULL, author TEXT NOT NULL, message TEXT NOT NULL)"""

    def __init__(self, url):
        import psycopg  # only needed for PostgreSQL, see requirements.txt

        self.psycopg = psycopg
        self.errors = (psycopg.Error,)
        self.url = url
        self.run(self.create_table)

    def connect(self):
        return self.psycopg.connect(self.url, connect_timeout=3)


def open_logbook():
    url = os.environ.get("DATABASE_URL")
    if url:
        return PostgresLog(url)
    return FileLog(os.environ.get("DATA_DIR") or Path(__file__).parent / "data")
