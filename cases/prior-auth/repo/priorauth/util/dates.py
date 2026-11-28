"""Date helpers."""
from __future__ import annotations

from datetime import date, datetime
from typing import Optional


def parse_date(text: str) -> Optional[date]:
    """Parse an ISO date (YYYY-MM-DD). Returns None for blank text; raises ValueError otherwise."""
    text = (text or "").strip()
    if not text:
        return None
    return datetime.strptime(text, "%Y-%m-%d").date()


def parse_timestamp(text: str) -> Optional[datetime]:
    """Parse an ISO timestamp such as 2026-02-03T14:22:10Z. Returns None for blank text."""
    text = (text or "").strip()
    if not text:
        return None
    return datetime.strptime(text.replace("Z", ""), "%Y-%m-%dT%H:%M:%S")


def age_on(dob: date, on: date) -> int:
    years = on.year - dob.year
    if (on.month, on.day) < (dob.month, dob.day):
        years -= 1
    return years
