import json
import sqlite3
import tempfile
import unittest
from pathlib import Path

from recon import cli, db
from recon.report import fmt, reconciliation_report


def write_records(d: Path):
    (d / "merchants.json").write_text(json.dumps([{"merchant_id": "M001", "name": "Acme Outdoors", "country": "US", "currency": "USD",
                                                   "status": "active", "is_test": 0, "opened_at": "2025-01-01", "closed_at": None}]))
    led = sqlite3.connect(str(d / "ledger.db"))
    led.execute("CREATE TABLE ledger_entries (entry_id INTEGER PRIMARY KEY, merchant_id TEXT, reference TEXT, entry_type TEXT,"
                " amount_cents INTEGER, currency TEXT, created_at TEXT, idempotency_key TEXT)")
    led.execute("INSERT INTO ledger_entries VALUES (1,'M001','ref-1','payment',1000,'USD','2026-01-05T10:00:00Z',NULL)")
    led.execute("INSERT INTO ledger_entries VALUES (2,'M001','ref-2','payment',2000,'USD','2026-01-05T11:00:00Z',NULL)")
    led.commit()
    led.close()
    (d / "processor_transactions.csv").write_text(
        "txn_id,merchant_id,reference,txn_type,amount,fee,currency,processed_at,settlement_id\n"
        "T1,M001,ref-1,sale,10.00,0.59,USD,2026-01-05T10:00:00Z,STL-1\n")
    (d / "bank_feed.csv").write_text("bank_ref,posted_date,value_date,amount,description\nB1,01/06/2026,2026-01-05,9.41,LARKSPUR SETTLE STL-1\n")


class BuildTests(unittest.TestCase):
    def test_build_and_report(self):
        tmp = Path(tempfile.mkdtemp())
        rec = tmp / "records"
        rec.mkdir()
        write_records(rec)
        counts = cli.build(rec, tmp / "work" / "recon.db")
        self.assertEqual(counts, {"merchants": 1, "ledger_entries": 2, "processor_txns": 1, "bank_deposits": 1})
        conn = db.connect(tmp / "work" / "recon.db")
        text = reconciliation_report(conn)
        self.assertIn("Ledger payments: 2", text)
        self.assertIn("Unmatched against processor: 1", text)

    def test_fmt(self):
        self.assertEqual(fmt(123456), "1,234.56")
        self.assertEqual(fmt(-5), "-0.05")


if __name__ == "__main__":
    unittest.main()
