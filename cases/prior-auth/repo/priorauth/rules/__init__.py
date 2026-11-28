"""Rule registry. To add a rule: write a Rule subclass in this package and append it to DEFAULT_RULES."""
from __future__ import annotations

from typing import List

from .age_limit import AgeLimitRule
from .base import Rule
from .coverage_active import CoverageActiveRule
from .icd10_format import Icd10FormatRule
from .network import InNetworkRule

DEFAULT_RULES: List[Rule] = [
    CoverageActiveRule(),
    Icd10FormatRule(),
    AgeLimitRule(),
    InNetworkRule(),
]
