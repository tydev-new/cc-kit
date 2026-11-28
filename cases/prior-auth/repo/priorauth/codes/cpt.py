"""CPT / HCPCS procedure code checks."""
from __future__ import annotations

import re

_CPT = re.compile(r"^\d{5}$")
_HCPCS = re.compile(r"^[A-V]\d{4}$")


def is_valid(code: str) -> bool:
    return bool(_CPT.match(code or "") or _HCPCS.match(code or ""))
