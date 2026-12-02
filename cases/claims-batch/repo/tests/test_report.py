import unittest

from harbor.loader import load_claims
from harbor.report import summarize
from tests.helpers import FIXTURE_CLAIMS


class ReportTests(unittest.TestCase):
    def test_fixture_summary_counts(self):
        claims, skipped = load_claims(FIXTURE_CLAIMS)
        text = summarize(claims, skipped)
        self.assertIn("claims loaded: 4", text)
        self.assertIn("rows skipped: 0", text)
        self.assertIn("paid: 2", text)
        self.assertIn("denied: 2", text)
        self.assertIn("paid dollars (from extract): 2300.00", text)

    def test_real_extract_report_runs(self):
        claims, skipped = load_claims()
        text = summarize(claims, skipped)
        self.assertIn("Harbor Mutual claims extract", text)
        self.assertIn("claims loaded:", text)
        self.assertGreaterEqual(len(claims), 1)


if __name__ == "__main__":
    unittest.main()
