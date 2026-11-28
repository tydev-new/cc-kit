from datetime import date

from priorauth.rules.age_limit import AgeLimitRule
from priorauth.rules.base import Context
from priorauth.rules.coverage_active import CoverageActiveRule
from priorauth.rules.icd10_format import Icd10FormatRule
from priorauth.rules.network import InNetworkRule

from helpers import member, policy, provider, request

AS_OF = date(2026, 3, 31)


def ctx(**kw):
    base = dict(request=request(), member=member(), provider=provider(), policy=policy(), as_of=AS_OF)
    base.update(kw)
    return Context(**base)


def test_coverage_active_passes():
    assert CoverageActiveRule().check(ctx()).outcome == "pass"


def test_coverage_terminated_denies():
    r = CoverageActiveRule().check(ctx(member=member(status="terminated")))
    assert (r.outcome, r.reason) == ("deny", "not_covered")


def test_coverage_missing_member_pends():
    assert CoverageActiveRule().check(ctx(member=None)).outcome == "pend"


def test_age_limit_minor_denied():
    r = AgeLimitRule().check(ctx(member=member(dob=date(2015, 1, 1))))
    assert r.outcome == "deny"


def test_age_limit_unknown_dob_passes():
    assert AgeLimitRule().check(ctx(member=member(dob=None))).outcome == "pass"


def test_icd10_format_pends_on_bad_code():
    assert Icd10FormatRule().check(ctx(request=request(icd10="M5416"))).outcome == "pend"


def test_network_out_pends():
    r = InNetworkRule().check(ctx(provider=provider(network_status="out-of-network")))
    assert (r.outcome, r.reason) == ("pend", "out_of_network")
