from datetime import date

from priorauth.engine import Engine

from helpers import member, policy, provider, request


def engine(**members):
    m = {"M1": member(**members)} if members else {"M1": member()}
    return Engine(m, {"1234567893": provider()}, {"72148": policy(), "97110": policy(cpt="97110", requires_auth=False)},
                  as_of=date(2026, 3, 31))


def test_happy_path_approved():
    d = engine().decide(request())
    assert d.outcome == "approved"


def test_deny_beats_pend():
    d = engine(status="terminated").decide(request(icd10="bad"))
    assert d.outcome == "denied"
    assert d.reasons == ["not_covered"]


def test_pend_when_bad_dx():
    d = engine().decide(request(icd10="M5416"))
    assert d.outcome == "pended"


def test_no_auth_required_is_approved():
    d = engine().decide(request(cpt="97110"))
    assert (d.outcome, d.reasons) == ("approved", ["no_auth_required"])


def test_decide_all():
    out = engine().decide_all([request(request_id="A"), request(request_id="B")])
    assert [d.request_id for d in out] == ["A", "B"]
