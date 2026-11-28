from pathlib import Path

from priorauth.loaders.members import load_members
from priorauth.loaders.policy import load_policy
from priorauth.loaders.providers import load_providers
from priorauth.loaders.requests import load_requests

FIX = Path(__file__).parent / "fixtures"


def test_load_members():
    m = load_members(FIX / "members.csv")
    assert m["M000001"].last_name == "Rivera"
    assert str(m["M000001"].dob) == "1971-04-09"


def test_load_providers():
    assert load_providers(FIX / "providers.json")["1234567893"].specialty == "Orthopedics"


def test_load_policy():
    p = load_policy(FIX / "policy_rules.json")
    assert p["72148"].min_conservative_weeks == 6


def test_load_requests():
    reqs = load_requests(FIX / "requests.csv")
    assert reqs[0].request_id == "PA-2026-000001"
    assert reqs[0].conservative_therapy_weeks == 8
