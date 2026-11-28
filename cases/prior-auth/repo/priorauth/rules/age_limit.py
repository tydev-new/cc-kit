"""Procedure age limits from the policy file."""
from __future__ import annotations

from ..models import RuleResult
from ..util.dates import age_on
from .base import Context, Rule


class AgeLimitRule(Rule):
    name = "age_limit"

    def check(self, ctx: Context) -> RuleResult:
        policy, member = ctx.policy, ctx.member
        if policy is None or member is None or member.dob is None:
            return self.ok()
        age = age_on(member.dob, ctx.as_of)
        if policy.min_age is not None and age < policy.min_age:
            return self.deny("age_limit")
        if policy.max_age is not None and age > policy.max_age:
            return self.deny("age_limit")
        return self.ok()
