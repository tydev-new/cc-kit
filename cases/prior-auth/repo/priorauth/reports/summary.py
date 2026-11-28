"""Decision summary report: counts by outcome, and by procedure code.

This is the pattern for reports: a pure function that takes decisions (and the lookups it needs)
and returns text. The CLI prints it. Tests call the function directly.
"""
from __future__ import annotations

from collections import Counter, defaultdict
from typing import Dict, List

from ..models import Decision, Request


def summarize(decisions: List[Decision], requests: List[Request]) -> str:
    by_id: Dict[str, Request] = {r.request_id: r for r in requests}
    outcomes = Counter(d.outcome for d in decisions)
    reasons = Counter(reason for d in decisions for reason in d.reasons)
    by_cpt: Dict[str, Counter] = defaultdict(Counter)
    for d in decisions:
        req = by_id.get(d.request_id)
        by_cpt[req.cpt if req else "?"][d.outcome] += 1

    lines = ["Decision summary", "================", "Total requests: %d" % len(decisions)]
    for name in ("approved", "denied", "pended"):
        lines.append("  %-9s %d" % (name, outcomes.get(name, 0)))
    lines.append("")
    lines.append("Top reasons")
    for reason, n in reasons.most_common(8):
        lines.append("  %-26s %d" % (reason, n))
    lines.append("")
    lines.append("By procedure (approved / denied / pended)")
    for cpt in sorted(by_cpt):
        c = by_cpt[cpt]
        lines.append("  %-7s %4d / %4d / %4d" % (cpt, c["approved"], c["denied"], c["pended"]))
    return "\n".join(lines)
