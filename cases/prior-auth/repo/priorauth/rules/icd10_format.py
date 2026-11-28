"""Diagnosis code must be a valid ICD-10 code."""
from __future__ import annotations

from ..codes import icd10
from ..models import RuleResult
from .base import Context, Rule


class Icd10FormatRule(Rule):
    name = "icd10_format"

    def check(self, ctx: Context) -> RuleResult:
        if not icd10.is_valid(ctx.request.icd10):
            return self.pend("invalid_diagnosis_code")
        return self.ok()
