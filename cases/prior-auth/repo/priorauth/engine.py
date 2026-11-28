"""Run every rule against a request and combine the results.

Any deny wins. Otherwise any pend wins. Otherwise approved.
Procedures that are not in the policy file do not need prior auth and are approved.
"""
from __future__ import annotations

from datetime import date
from typing import Dict, Iterable, List, Optional

from . import config
from .models import Decision, Member, PolicyRule, Provider, Request, RuleResult
from .rules import DEFAULT_RULES
from .rules.base import Context, Rule


class Engine:
    def __init__(
        self,
        members: Dict[str, Member],
        providers: Dict[str, Provider],
        policy: Dict[str, PolicyRule],
        rules: Optional[List[Rule]] = None,
        as_of: Optional[date] = None,
    ):
        self.members = members
        self.providers = providers
        self.policy = policy
        self.rules = rules if rules is not None else DEFAULT_RULES
        self.as_of = as_of or date.today()

    def decide(self, request: Request) -> Decision:
        policy = self.policy.get(request.cpt)
        if policy is not None and not policy.requires_auth:
            return Decision(request.request_id, config.APPROVED, ["no_auth_required"])
        if policy is None:
            return Decision(request.request_id, config.APPROVED, ["no_auth_required"])
        ctx = Context(
            request=request,
            member=self.members.get(request.member_id),
            provider=self.providers.get(request.provider_npi),
            policy=policy,
            as_of=self.as_of,
        )
        results: List[RuleResult] = [rule.check(ctx) for rule in self.rules]
        denies = [r.reason for r in results if r.outcome == "deny"]
        pends = [r.reason for r in results if r.outcome == "pend"]
        if denies:
            return Decision(request.request_id, config.DENIED, denies)
        if pends:
            return Decision(request.request_id, config.PENDED, pends)
        return Decision(request.request_id, config.APPROVED, [])

    def decide_all(self, requests: Iterable[Request]) -> List[Decision]:
        return [self.decide(r) for r in requests]
