import json
import tempfile
import unittest
from pathlib import Path

from recon.importers.bank import import_bank
from recon.importers.merchants import import_merchants
from recon.importers.processor import import_processor
from tests.support import memdb


class ImporterTests(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp())

    def test_processor(self):
        p = self.tmp / "p.csv"
        p.write_text("txn_id,merchant_id,reference,txn_type,amount,fee,currency,processed_at,settlement_id\n"
                     "T1,M001,ref-1,sale,10.00,0.59,USD,2026-01-05T10:00:00Z,STL-1\n")
        conn = memdb()
        self.assertEqual(import_processor(conn, p), 1)
        row = conn.execute("SELECT * FROM processor_txns").fetchone()
        self.assertEqual((row["amount_cents"], row["fee_cents"], row["processed_date"]), (1000, 59, "2026-01-05"))

    def test_bank(self):
        p = self.tmp / "b.csv"
        p.write_text("bank_ref,posted_date,value_date,amount,description\nB1,01/06/2026,2026-01-05,9.41,LARKSPUR SETTLE STL-1\n")
        conn = memdb()
        import_bank(conn, p)
        row = conn.execute("SELECT * FROM bank_deposits").fetchone()
        self.assertEqual((row["posted_date"], row["amount_cents"]), ("2026-01-06", 941))

    def test_merchants(self):
        p = self.tmp / "m.json"
        p.write_text(json.dumps([{"merchant_id": "M001", "name": "Acme", "country": "US", "currency": "USD",
                                  "status": "active", "is_test": 0, "opened_at": "2025-01-01", "closed_at": None}]))
        conn = memdb()
        self.assertEqual(import_merchants(conn, p), 1)


if __name__ == "__main__":
    unittest.main()
