import sqlite3
import unittest

from recon import db


class MigrationTests(unittest.TestCase):
    def test_applies_all_in_order(self):
        conn = sqlite3.connect(":memory:")
        applied = db.migrate(conn)
        self.assertEqual(applied[0], "001_init.sql")
        self.assertEqual(applied, sorted(applied))

    def test_is_idempotent(self):
        conn = sqlite3.connect(":memory:")
        db.migrate(conn)
        self.assertEqual(db.migrate(conn), [])

    def test_view_exists(self):
        conn = sqlite3.connect(":memory:")
        db.migrate(conn)
        names = {r[0] for r in conn.execute("SELECT name FROM sqlite_master WHERE type='view'")}
        self.assertIn("v_daily_balance", names)


if __name__ == "__main__":
    unittest.main()
