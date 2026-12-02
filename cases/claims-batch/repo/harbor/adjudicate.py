"""Re-run a subset of the nightly rules against a loaded claim.

This port checks that the policy is known and in force, and it applies
the deductible for collision and comprehensive. Other policy rules are
not ported yet.
"""
from typing import Dict, Optional

from .models import Claim, Decision, Policy


def adjudicate(claim: Claim, policies: Dict[str, Policy]) -> Decision:
    policy = policies.get(claim.policy_no)
    if policy is None:
        return Decision(claim.claim_id, "hold", ("unknown_policy",), 0.0)
    if policy.status != "A" or not (policy.effective <= claim.loss_date <= policy.end_date):
        return Decision(claim.claim_id, "deny", ("not_in_force",), 0.0)
    if claim.coverage in {"COLL", "COMP"}:
        if claim.amount <= policy.deductible:
            return Decision(claim.claim_id, "deny", ("under_deductible",), 0.0)
        return Decision(
            claim.claim_id,
            "pay",
            (),
            round(claim.amount - policy.deductible, 2),
        )
    return Decision(claim.claim_id, "pay", (), round(claim.amount, 2))


def adjudicate_all(claims, policies: Dict[str, Policy]):
    return [adjudicate(claim, policies) for claim in claims]


def find_claim(claims, claim_id: str) -> Optional[Claim]:
    for claim in claims:
        if claim.claim_id == claim_id:
            return claim
    return None
