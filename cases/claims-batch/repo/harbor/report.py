"""Summarize the extract the way the desk uses it today: trust STATUS."""
from collections import Counter
from typing import Iterable, List

from .models import Claim, Decision

STATUS_LABELS = {"P": "paid", "D": "denied", "H": "held", "O": "open"}


def summarize(claims: Iterable[Claim], skipped: int = 0) -> str:
    claims = list(claims)
    counts = Counter(STATUS_LABELS.get(c.status, c.status or "?") for c in claims)
    paid = [c for c in claims if c.status == "P"]
    paid_total = 0.0
    for claim in paid:
        paid_total += claim.paid_amount if claim.paid_amount is not None else claim.amount
    lines = [
        "Harbor Mutual claims extract",
        "claims loaded: %d" % len(claims),
        "rows skipped: %d" % skipped,
        "paid: %d" % counts.get("paid", 0),
        "denied: %d" % counts.get("denied", 0),
        "held: %d" % counts.get("held", 0),
        "open: %d" % counts.get("open", 0),
        "paid dollars (from extract): %.2f" % paid_total,
    ]
    return "\n".join(lines)


def format_decision(decision: Decision) -> str:
    reason = ", ".join(decision.reasons) if decision.reasons else "ok"
    return "%s  %s  pay=%.2f  (%s)" % (
        decision.claim_id,
        decision.outcome,
        decision.pay_amount,
        reason,
    )


def format_decisions(decisions: List[Decision]) -> str:
    return "\n".join(format_decision(d) for d in decisions)
