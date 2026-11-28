import unittest

from recon import matching
from tests.support import add_ledger, add_processor, memdb


class MatchingTests(unittest.TestCase):
    def test_matched_payment_is_not_listed(self):
        conn = memdb()
        add_ledger(conn)
        add_processor(conn)
        self.assertEqual(matching.unmatched_ledger(conn), [])

    def test_amount_mismatch_is_listed(self):
        conn = memdb()
        add_ledger(conn, amount_cents=1000)
        add_processor(conn, amount_cents=1001)
        self.assertEqual(len(matching.unmatched_ledger(conn)), 1)

    def test_missing_processor_row_is_listed(self):
        conn = memdb()
        add_ledger(conn)
        self.assertEqual(matching.unmatched_ledger(conn)[0]["reference"], "ref-1")

    def test_refunds_are_not_payments(self):
        conn = memdb()
        add_ledger(conn, entry_type="refund", amount_cents=-500)
        self.assertEqual(matching.unmatched_ledger(conn), [])

    def test_daily_balance_sums_by_utc_day(self):
        conn = memdb()
        add_ledger(conn, amount_cents=1000, created_at="2026-01-05T10:00:00Z")
        add_ledger(conn, reference="r2", entry_type="fee", amount_cents=-59, created_at="2026-01-05T11:00:00Z")
        rows = matching.daily_balance(conn)
        self.assertEqual((rows[0]["day"], rows[0]["net_cents"]), ("2026-01-05", 941))


if __name__ == "__main__":
    unittest.main()
