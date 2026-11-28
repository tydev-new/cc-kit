"""ICD-10-CM diagnosis code checks."""
from __future__ import annotations

import re

_PATTERN = re.compile(r"^[A-Z]\d{2}(\.[A-Z0-9]{1,4})?$")


def is_valid(code: str) -> bool:
    """True when the code looks like a dotted ICD-10-CM code, for example M54.16."""
    return bool(_PATTERN.match(code or ""))
