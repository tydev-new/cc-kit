from priorauth.models import Decision
from priorauth.reports.summary import summarize

from helpers import request


def test_summary_counts():
    reqs = [request(request_id="A", cpt="72148"), request(request_id="B", cpt="72148"), request(request_id="C", cpt="73721")]
    decisions = [Decision("A", "approved"), Decision("B", "denied", ["not_covered"]), Decision("C", "pended", ["out_of_network"])]
    text = summarize(decisions, reqs)
    assert "Total requests: 3" in text
    assert "not_covered" in text
    assert "72148" in text and "73721" in text
