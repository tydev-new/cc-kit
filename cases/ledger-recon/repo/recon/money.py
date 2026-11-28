"""Money parsing. Everything inside the app is integer minor units."""
from __future__ import annotations


def to_cents(text: str) -> int:
    """'12.50' -> 1250. '(12.50)' -> -1250 (bank statements show debits in parentheses). Blank is zero."""
    text = (text or "").strip()
    if not text:
        return 0
    negative = text.startswith("(") and text.endswith(")")
    value = int(round(float(text.strip("()")) * 100))
    return -value if negative else value
