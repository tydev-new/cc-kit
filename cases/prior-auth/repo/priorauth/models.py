"""Plain data classes shared by loaders, rules and reports."""
from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date, datetime
from typing import List, Optional


@dataclass
class Member:
    member_id: str
    first_name: str
    last_name: str
    dob: Optional[date]
    plan: str
    status: str
    effective_date: Optional[date]
    term_date: Optional[date]


@dataclass
class Provider:
    npi: str
    name: str
    specialty: str
    network_status: str


@dataclass
class PolicyRule:
    cpt: str
    description: str
    requires_auth: bool
    min_age: Optional[int] = None
    max_age: Optional[int] = None
    allowed_dx_prefixes: List[str] = field(default_factory=list)
    min_conservative_weeks: Optional[int] = None
    standard_sla_days: int = 14
    urgent_sla_hours: int = 72


@dataclass
class Request:
    request_id: str
    member_id: str
    provider_npi: str
    cpt: str
    icd10: str
    priority: str
    submitted_at: Optional[datetime]
    service_date: Optional[date]
    billed_amount: str
    conservative_therapy_weeks: Optional[int]
    docs_attached: str
    source_system: str


@dataclass
class RuleResult:
    rule: str
    outcome: str  # "pass", "deny" or "pend"
    reason: str = ""


@dataclass
class Decision:
    request_id: str
    outcome: str
    reasons: List[str] = field(default_factory=list)
