"""Builders for tests, so each test only states what matters."""
from datetime import date, datetime

from priorauth.models import Member, PolicyRule, Provider, Request


def member(**kw):
    base = dict(member_id="M1", first_name="Ann", last_name="Lee", dob=date(1980, 5, 1), plan="PPO-GOLD",
                status="active", effective_date=date(2020, 1, 1), term_date=None)
    base.update(kw)
    return Member(**base)


def provider(**kw):
    base = dict(npi="1234567893", name="Dr. Test", specialty="Orthopedics", network_status="in-network")
    base.update(kw)
    return Provider(**base)


def policy(**kw):
    base = dict(cpt="72148", description="MRI lumbar spine", requires_auth=True, min_age=18, max_age=None,
                allowed_dx_prefixes=["M54"], min_conservative_weeks=6)
    base.update(kw)
    return PolicyRule(**base)


def request(**kw):
    base = dict(request_id="PA-1", member_id="M1", provider_npi="1234567893", cpt="72148", icd10="M54.16",
                priority="standard", submitted_at=datetime(2026, 2, 3, 14, 0, 0), service_date=date(2026, 2, 10),
                billed_amount="125000", conservative_therapy_weeks=8, docs_attached="Y", source_system="A")
    base.update(kw)
    return Request(**base)
