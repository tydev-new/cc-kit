from dataclasses import dataclass
from datetime import date
from typing import Optional


@dataclass(frozen=True)
class Policy:
    policy_no: str
    effective: date
    end_date: date
    status: str
    deductible: float
    coverages: frozenset


@dataclass(frozen=True)
class Claim:
    claim_id: str
    policy_no: str
    loss_date: date
    filed_date: date
    coverage: str
    amount: float
    status: str
    decision_date: Optional[date]
    paid_amount: Optional[float]
    appeal_outcome: str


@dataclass(frozen=True)
class Decision:
    claim_id: str
    outcome: str
    reasons: tuple
    pay_amount: float = 0.0
