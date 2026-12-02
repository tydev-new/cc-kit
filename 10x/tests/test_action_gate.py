"""Exercise a proposed Slice 3 write on a disposable in-memory target only."""
import unittest
from dataclasses import dataclass, replace

from test_live_build import rows


@dataclass(frozen=True)
class Proposal:
    kind: str
    record: str
    note: str


class DemoExecutor:
    """Tiny rehearsal stub: no live APIs, credentials, or filesystem writes."""
    def __init__(self, kind, trusted_examples):
        self.kind = kind
        self.trusted_examples = trusted_examples
        self.writes = {}

    def validate(self, proposal):
        return (proposal.kind == self.kind
                and self.trusted_examples.get(proposal.record) == proposal.note
                and bool(proposal.note))

    def preview(self, proposal):
        return proposal if self.validate(proposal) else None

    def apply(self, proposal, approved_preview=None):
        # approved_preview is supplied by the test acting as the human reviewer,
        # not by the proposal generator. Real approvals need a trusted identity.
        if not self.validate(proposal) or approved_preview != proposal:
            return "blocked"
        key = (proposal.kind, proposal.record)
        if key in self.writes:
            return "already applied"
        self.writes[key] = proposal.note
        return "applied to stub"


class ActionDemo(unittest.TestCase):
    def exercise_case(self, kind, record, note):
        demo = DemoExecutor(kind, {record: note})
        proposal = Proposal(kind, record, note)
        preview = demo.preview(proposal)
        self.assertEqual(preview, proposal)
        self.assertEqual(demo.writes, {})
        self.assertEqual(demo.apply(proposal), "blocked")
        self.assertEqual(demo.apply(replace(proposal, kind="live_write"), preview), "blocked")
        self.assertEqual(demo.apply(replace(proposal, record="wrong_record"), preview), "blocked")
        self.assertEqual(demo.apply(replace(proposal, note="changed after review"), preview), "blocked")
        self.assertEqual(demo.writes, {})
        self.assertEqual(demo.apply(proposal, preview), "applied to stub")
        self.assertEqual(demo.apply(proposal, preview), "already applied")
        self.assertEqual(demo.writes, {(kind, record): note})
        print(f"\n{kind} {record}: {note} (one approved stub write; replay did not duplicate it)")

    def test_prior_auth_review_task_not_authorization(self):
        found = next(r for r in rows("prior-auth", "requests.csv")
                     if r["request_id"] == "PA-2026-006179")
        self.assertEqual(found["submitted_at"], "2026-02-14 15:46:52")
        self.exercise_case("clock_review_task", found["request_id"],
                           f"Verify the upstream zone for source {found['source_system']}.")

    def test_returns_ops_ticket_not_refund(self):
        found = next(r for r in rows("returns", "returns.csv") if r["rma_id"] == "RMA-000019")
        self.assertEqual(found["reason"], "arrived broken")
        self.exercise_case("ops_investigation_ticket", found["rma_id"],
                           f"Check packing or carrier evidence for {found['sku']}; cause unconfirmed.")

    def test_ledger_followup_not_posting(self):
        found = next(r for r in rows("ledger-recon", "bank_feed.csv") if r["bank_ref"] == "BK10000686")
        self.assertEqual(found["description"], "LARKSPUR SETTLE MULTI M003")
        self.exercise_case("recon_followup", found["bank_ref"],
                           "Request processor batch detail for merchant M003; no settlement linked.")
