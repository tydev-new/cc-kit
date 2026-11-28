"""Load providers.json."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Dict

from ..models import Provider


def load_providers(path: Path) -> Dict[str, Provider]:
    with open(path, encoding="utf-8") as f:
        raw = json.load(f)
    return {
        p["npi"]: Provider(npi=p["npi"], name=p["name"], specialty=p["specialty"], network_status=p["network_status"])
        for p in raw
    }
