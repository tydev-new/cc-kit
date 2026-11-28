"""Date helpers."""
from __future__ import annotations


def utc_date(text: str) -> str:
    """The calendar date (YYYY-MM-DD) of an ISO timestamp, as written."""
    return text.strip()[:10]
