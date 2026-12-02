import tempfile
import unittest
from pathlib import Path

from harbor.loader import load_claims, load_policies
from tests.helpers import FIXTURE_CLAIMS, FIXTURE_POLICIES


class LoaderTests(unittest.TestCase):
    def test_fixture_policies_load(self):
        policies = load_policies(FIXTURE_POLICIES)
        self.assertEqual(len(policies), 3)
        by_no = {p.policy_no: p for p in policies}
        self.assertEqual(by_no["00010001"].deductible, 500.00)
        self.assertIn("COLL", by_no["00010001"].coverages)
        self.assertEqual(by_no["00010002"].status, "C")

    def test_fixture_claims_load_with_no_skips(self):
        claims, skipped = load_claims(FIXTURE_CLAIMS)
        self.assertEqual(skipped, 0)
        self.assertEqual(len(claims), 4)
        self.assertEqual(claims[0].claim_id, "FX0001")
        self.assertEqual(claims[0].amount, 2000.00)

    def test_records_policies_load(self):
        policies = load_policies()
        self.assertGreaterEqual(len(policies), 1)

    def test_records_claims_load(self):
        claims, skipped = load_claims()
        self.assertGreaterEqual(len(claims), 1)
        self.assertGreaterEqual(skipped, 0)

    def test_unparseable_date_is_skipped(self):
        body = (
            "claim_id,policy_no,loss_date,filed_date,coverage,amount,"
            "status,decision_date,paid_amount,appeal_outcome\n"
            "BAD1,00010001,not-a-date,2026-04-03,COLL,100.00,P,2026-04-04,100.00,\n"
            "OK1,00010001,2026-04-01,2026-04-03,COLL,100.00,P,2026-04-04,100.00,\n"
        )
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "claims.csv"
            path.write_text(body)
            claims, skipped = load_claims(path)
        self.assertEqual(skipped, 1)
        self.assertEqual(len(claims), 1)
        self.assertEqual(claims[0].claim_id, "OK1")


if __name__ == "__main__":
    unittest.main()
