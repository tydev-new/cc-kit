"""Load requests.csv into Request objects."""
from __future__ import annotations

import csv
from pathlib import Path
from typing import List

from ..models import Request
from ..util.dates import parse_date, parse_timestamp
from ..util.text import clean, to_int


def load_requests(path: Path) -> List[Request]:
    out: List[Request] = []
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            try:
                submitted = parse_timestamp(row["submitted_at"])
            except ValueError:
                submitted = None
            try:
                service = parse_date(row["service_date"])
            except ValueError:
                service = None
            out.append(
                Request(
                    request_id=clean(row["request_id"]),
                    member_id=clean(row["member_id"]),
                    provider_npi=clean(row["provider_npi"]),
                    cpt=clean(row["cpt"]),
                    icd10=clean(row["icd10"]),
                    priority=clean(row["priority"]),
                    submitted_at=submitted,
                    service_date=service,
                    billed_amount=clean(row["billed_amount"]),
                    conservative_therapy_weeks=to_int(row["conservative_therapy_weeks"]),
                    docs_attached=clean(row["docs_attached"]),
                    source_system=clean(row["source_system"]),
                )
            )
    return out
