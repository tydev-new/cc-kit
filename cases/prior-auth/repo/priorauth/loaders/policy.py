"""Load policy_rules.json."""
from __future__ import annotations

import json
from pathlib import Path
from typing import Dict

from ..models import PolicyRule


def load_policy(path: Path) -> Dict[str, PolicyRule]:
    with open(path, encoding="utf-8") as f:
        raw = json.load(f)
    return {r["cpt"]: PolicyRule(**r) for r in raw["procedures"]}
