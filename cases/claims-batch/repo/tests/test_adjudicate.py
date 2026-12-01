import unittest
from datetime import date

from harbor.adjudicate import adjudicate
from harbor.loader import load_claims, load_policies, policies_by_number
from harbor.models import Claim, Policy
from tests.helpers import FIXTURE_CLAIMS, FIXTURE_POLICIES


def _policy(**overrides):
    data = dict(
        policy_no="00010001",
        effective=date(2025, 1, 1),
        end_date=date(2026, 12, 31),
        status="A",
        deductible=500.00,
        coverages=frozenset({"COLL", "COMP", "LIAB"}),
    )
    data.update(overrides)
    return Policy(**data)


def _claim(**overrides):
    data = dict(
        claim_id="FX0001",
        policy_no="00010001",
        loss_date=date(2026, 4, 1),
        filed_date=date(2026, 4, 3),
        coverage="COLL",
        amount=2000.00,
        status="P",
        decision_date=date(2026, 4, 4),
        paid_amount=1500.00,
        appeal_outcome="",
    )
    data.update(overrides)
    return Claim(**data)


class AdjudicateTests(unittest.TestCase):
    def test_collision_pays_net_of_deductible(self):
        decision = adjudicate(_claim(), {"00010001": _policy()})
        self.assertEqual(decision.outcome, "pay")
        self.assertEqual(decision.pay_amount, 1500.00)

    def test_liability_has_no_deductible(self):
        decision = adjudicate(
            _claim(coverage="LIAB", amount=800.00, paid_amount=800.00),
            {"00010001": _policy()},
        )
        self.assertEqual(decision.outcome, "pay")
        self.assertEqual(decision.pay_amount, 800.00)

    def test_under_deductible_is_denied(self):
        decision = adjudicate(_claim(amount=100.00), {"00010001": _policy()})
        self.assertEqual(decision.outcome, "deny")
        self.assertIn("under_deductible", decision.reasons)

    def test_cancelled_policy_is_denied(self):
        decision = adjudicate(
            _claim(policy_no="00010002", loss_date=date(2026, 2, 1)),
            {"00010002": _policy(policy_no="00010002", status="C", end_date=date(2025, 12, 31))},
        )
        self.assertEqual(decision.outcome, "deny")
        self.assertIn("not_in_force", decision.reasons)

    def test_loss_outside_term_is_denied(self):
        decision = adjudicate(
            _claim(loss_date=date(2024, 6, 1)),
            {"00010001": _policy()},
        )
        self.assertEqual(decision.outcome, "deny")
        self.assertIn("not_in_force", decision.reasons)

    def test_unknown_policy_is_held(self):
        decision = adjudicate(_claim(policy_no="99999999"), {"00010001": _policy()})
        self.assertEqual(decision.outcome, "hold")
        self.assertIn("unknown_policy", decision.reasons)

    def test_fixture_collision_matches_port(self):
        claims, skipped = load_claims(FIXTURE_CLAIMS)
        self.assertEqual(skipped, 0)
        policies = policies_by_number(load_policies(FIXTURE_POLICIES))
        first = next(c for c in claims if c.claim_id == "FX0001")
        decision = adjudicate(first, policies)
        self.assertEqual(decision.outcome, "pay")
        self.assertEqual(decision.pay_amount, 1500.00)


if __name__ == "__main__":
    unittest.main()
