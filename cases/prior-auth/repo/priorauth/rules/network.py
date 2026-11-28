"""Out-of-network providers need a pend for review."""
from __future__ import annotations

from ..models import RuleResult
from .base import Context, Rule


class InNetworkRule(Rule):
    name = "in_network"

    def check(self, ctx: Context) -> RuleResult:
        if ctx.provider is None:
            return self.pend("provider_not_found")
        if ctx.provider.network_status != "in-network":
            return self.pend("out_of_network")
        return self.ok()
