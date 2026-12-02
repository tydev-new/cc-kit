"""Load the CSV extracts of the mainframe files.

Rows that do not parse are skipped. The report prints the skip count.
"""
import csv
from datetime import date
from pathlib import Path
from typing import List, Optional, Tuple

from .models import Claim, Policy

RECORDS_DIR = Path(__file__).resolve().parent.parent / "records"


def _parse_date(value: str) -> date:
    """Accept only YYYY-MM-DD."""
    value = value.strip()
    if len(value) != 10 or value[4] != "-" or value[7] != "-":
        raise ValueError("expected YYYY-MM-DD, got %r" % value)
    return date.fromisoformat(value)


def _parse_amount(value: str) -> float:
    return float(value.strip())


def _optional_date(value: str) -> Optional[date]:
    value = (value or "").strip()
    if not value:
        return None
    return _parse_date(value)


def _optional_amount(value: str) -> Optional[float]:
    value = (value or "").strip()
    if not value:
        return None
    return _parse_amount(value)


def load_policies(path=None) -> List[Policy]:
    path = Path(path or RECORDS_DIR / "policies.csv")
    policies = []
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            coverages = frozenset(
                part.strip() for part in row["coverages"].split() if part.strip()
            )
            policies.append(
                Policy(
                    policy_no=row["policy_no"].strip(),
                    effective=_parse_date(row["effective_date"]),
                    end_date=_parse_date(row["end_date"]),
                    status=row["status"].strip(),
                    deductible=float(row["deductible"]),
                    coverages=coverages,
                )
            )
    return policies


def load_claims(path=None) -> Tuple[List[Claim], int]:
    """Return (claims, skipped_count). Rows that do not parse are skipped."""
    path = Path(path or RECORDS_DIR / "claims.csv")
    claims, skipped = [], 0
    with open(path, newline="") as f:
        for row in csv.DictReader(f):
            try:
                amount_raw = (row.get("amount") or "").strip()
                if not amount_raw:
                    raise ValueError("blank amount")
                claims.append(
                    Claim(
                        claim_id=row["claim_id"].strip(),
                        policy_no=row["policy_no"].strip(),
                        loss_date=_parse_date(row["loss_date"]),
                        filed_date=_parse_date(row["filed_date"]),
                        coverage=(row.get("coverage") or "").strip(),
                        amount=_parse_amount(amount_raw),
                        status=(row.get("status") or "").strip(),
                        decision_date=_optional_date(row.get("decision_date") or ""),
                        paid_amount=_optional_amount(row.get("paid_amount") or ""),
                        appeal_outcome=(row.get("appeal_outcome") or "").strip(),
                    )
                )
            except (ValueError, KeyError):
                skipped += 1
                continue
    return claims, skipped


def policies_by_number(policies: List[Policy]) -> dict:
    return {policy.policy_no: policy for policy in policies}
