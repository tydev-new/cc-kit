"""Member must have active coverage."""
from __future__ import annotations

from ..models import RuleResult
from .base import Context, Rule


class CoverageActiveRule(Rule):
    name = "coverage_active"

    def check(self, ctx: Context) -> RuleResult:
        if ctx.member is None:
            return self.pend("member_not_found")
        if ctx.member.status != "active":
            return self.deny("not_covered")
        return self.ok()
