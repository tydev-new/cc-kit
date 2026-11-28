"""Rule interface. A rule looks at one request in context and returns a RuleResult."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import date
from typing import Dict, Optional

from ..models import Member, PolicyRule, Provider, Request, RuleResult


@dataclass
class Context:
    request: Request
    member: Optional[Member]
    provider: Optional[Provider]
    policy: Optional[PolicyRule]
    as_of: date


class Rule:
    name = "rule"

    def check(self, ctx: Context) -> RuleResult:
        raise NotImplementedError

    def ok(self) -> RuleResult:
        return RuleResult(self.name, "pass")

    def deny(self, reason: str) -> RuleResult:
        return RuleResult(self.name, "deny", reason)

    def pend(self, reason: str) -> RuleResult:
        return RuleResult(self.name, "pend", reason)
