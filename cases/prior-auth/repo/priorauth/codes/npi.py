"""NPI (provider id) checks."""
from __future__ import annotations


def luhn_ok(npi: str) -> bool:
    """NPI check digit: Luhn over the 9 digits with the 80840 prefix."""
    if len(npi) != 10 or not npi.isdigit():
        return False
    digits = [int(c) for c in "80840" + npi]
    total = 0
    for i, d in enumerate(reversed(digits)):
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0
