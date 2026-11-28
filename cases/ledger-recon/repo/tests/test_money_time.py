import unittest

from recon.money import to_cents
from recon.timeutil import utc_date


class MoneyTimeTests(unittest.TestCase):
    def test_to_cents(self):
        self.assertEqual(to_cents("12.50"), 1250)
        self.assertEqual(to_cents("0.07"), 7)
        self.assertEqual(to_cents(""), 0)
        self.assertEqual(to_cents("(78.90)"), -7890)

    def test_utc_date(self):
        self.assertEqual(utc_date("2026-01-05T10:00:00Z"), "2026-01-05")


if __name__ == "__main__":
    unittest.main()
