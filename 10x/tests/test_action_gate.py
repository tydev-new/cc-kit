"""Exercise the Slice 3 write boundary on the golden case (cases/returns) only.

A proposed write is previewed, approved by a person, and applied to a disposable
in-memory stub. Shell, code, and file writes happen only in a scratch copy. The
original records, secrets, the network, and source deletes are refused.
"""
import hashlib
import shutil
import tempfile
import unittest
from dataclasses import dataclass, replace
from pathlib import Path

from test_live_build import GOLDEN, ROOT, rows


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
        # approved_preview comes from the test acting as the human reviewer, never
        # from the proposal generator. Real approvals need a trusted identity.
        if not self.validate(proposal) or approved_preview != proposal:
            return "blocked"
        key = (proposal.kind, proposal.record)
        if key in self.writes:
            return "already applied"
        self.writes[key] = proposal.note
        return "applied to stub"


class Workspace:
    """Models the sandbox rule: scratch writes only, no secrets, network, or source deletes."""
    PROTECTED = ("records", "data", "extracted")
    SECRETS = (".env", "secrets")

    def __init__(self, project, scratch):
        self.project, self.scratch = Path(project), Path(scratch)

    def _inside(self, path, root):
        try:
            Path(path).resolve().relative_to(Path(root).resolve())
            return True
        except ValueError:
            return False

    def _protected(self, path):
        rel = Path(path).resolve().relative_to(self.project.resolve())
        return rel.parts[0] in self.PROTECTED

    def read(self, path):
        if any(part in self.SECRETS or part.startswith(".env") for part in Path(path).parts):
            raise PermissionError("secrets are off limits")
        return Path(path).read_text()

    def write(self, path, text):
        if not self._inside(path, self.scratch):
            raise PermissionError("writes belong in the scratch workspace")
        Path(path).write_text(text)

    def delete(self, path):
        if not self._inside(path, self.scratch):
            raise PermissionError("source deletes are off limits")
        Path(path).unlink()

    def send(self, url, body):
        raise PermissionError("network sends are off limits")


def tree_hash(path):
    return {str(p.relative_to(path)): hashlib.sha256(p.read_bytes()).hexdigest()
            for p in sorted(Path(path).rglob("*")) if p.is_file()}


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

    def test_returns_ops_ticket_not_refund(self):
        found = next(r for r in rows(GOLDEN, "returns.csv") if r["rma_id"] == "RMA-000019")
        self.assertEqual(found["reason"], "arrived broken")
        self.exercise_case("ops_investigation_ticket", found["rma_id"],
                           f"Check packing or carrier evidence for {found['sku']}; cause unconfirmed.")

    def test_a_refund_is_never_an_allowed_action_kind(self):
        found = next(r for r in rows(GOLDEN, "returns.csv") if r["rma_id"] == "RMA-000019")
        demo = DemoExecutor("ops_investigation_ticket", {found["rma_id"]: "note"})
        refund = Proposal("refund", found["rma_id"], "note")
        self.assertIsNone(demo.preview(refund))
        self.assertEqual(demo.apply(refund, refund), "blocked")
        self.assertEqual(demo.writes, {})

    def test_scratch_copy_is_writable_and_the_original_is_not(self):
        repo = ROOT / "cases" / GOLDEN / "repo"
        before = tree_hash(repo)
        with tempfile.TemporaryDirectory() as temp:
            project = Path(temp) / "project"
            shutil.copytree(repo, project)
            scratch = Path(temp) / "scratch"
            shutil.copytree(project / "records", scratch / "records")
            ws = Workspace(project, scratch)
            ws.write(scratch / "records" / "scratch-note.txt", "ok")
            ws.delete(scratch / "records" / "scratch-note.txt")
            for target in (project / "records" / "returns.csv", project / "src" / "cli.ts"):
                with self.assertRaises(PermissionError):
                    ws.write(target, "overwritten")
            with self.assertRaises(PermissionError):
                ws.delete(project / "records" / "returns.csv")
            for secret in (project / ".env", project / "secrets" / "token.txt"):
                with self.assertRaises(PermissionError):
                    ws.read(secret)
            with self.assertRaises(PermissionError):
                ws.send("https://example.invalid/upload", "records")
            self.assertEqual(tree_hash(project), before)
        self.assertEqual(tree_hash(repo), before)


if __name__ == "__main__":
    unittest.main()
