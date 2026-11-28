"""Load members.csv."""
from __future__ import annotations

import csv
from pathlib import Path
from typing import Dict

from ..models import Member
from ..util.dates import parse_date
from ..util.text import clean


def load_members(path: Path) -> Dict[str, Member]:
    members: Dict[str, Member] = {}
    with open(path, newline="", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            try:
                dob = parse_date(row["dob"])
            except ValueError:
                dob = None  # unreadable date of birth: leave blank
            try:
                eff = parse_date(row["effective_date"])
                term = parse_date(row["term_date"])
            except ValueError:
                eff, term = None, None
            m = Member(
                member_id=clean(row["member_id"]),
                first_name=clean(row["first_name"]),
                last_name=clean(row["last_name"]),
                dob=dob,
                plan=clean(row["plan"]),
                status=clean(row["status"]),
                effective_date=eff,
                term_date=term,
            )
            members[m.member_id] = m
    return members
