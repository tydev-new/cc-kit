"""Offline rehearsal of the higher-slice guardrails on shipped synthetic records.

This replays hand-authored model replies and tool selections. It does not run
Claude, implement a production agent, or measure model accuracy.
"""
import re
import unittest
from collections import Counter
from decimal import Decimal

from test_live_build import rows


def validated_label(text, reply, labels):
    """Use an allowed label only with exact evidence; callers can abstain."""
    if not isinstance(reply, dict):
        return "review"
    label, quote = reply.get("label"), reply.get("quote")
    if not isinstance(label, str) or label not in labels:
        return "review"
    if not isinstance(quote, str) or not quote or quote not in text:
        return "review"
    return label


class ReadOnlyReplay:
    def __init__(self, tools, budget=2):
        self.tools = tools
        self.budget = budget
        self.trace = []

    def call(self, name, key):
        if name not in self.tools or len(self.trace) >= self.budget:
            return None
        self.trace.append((name, key))
        return self.tools[name](key)


class HigherSlices(unittest.TestCase):
    def test_prior_auth_slice2_is_rules_only(self):
        urgent = [r for r in rows("prior-auth", "requests.csv") if r["priority"] == "urgent"]
        all_ids = Counter(r["request_id"] for r in rows("prior-auth", "requests.csv"))
        missing_tz = Counter(r["source_system"] for r in urgent
                             if all_ids[r["request_id"]] == 1
                             and not re.search(r"(Z|[+-]\d\d:?\d\d)$", r["submitted_at"]))
        self.assertEqual(sum(missing_tz.values()), 310)
        self.assertGreater(missing_tz["B"], 0)
        print("\nPrior Auth S2: 0 model calls; missing explicit time zone by source:",
              dict(sorted(missing_tz.items())))

    def test_prior_auth_slice3_drafts_clock_evidence_not_decision(self):
        requests = rows("prior-auth", "requests.csv")
        lookup = {r["request_id"]: r for r in requests}
        def source_shape(source):
            return sorted({bool(re.search(r"(Z|[+-]\d\d:?\d\d)$", r["submitted_at"]))
                           for r in requests if r["source_system"] == source and r["submitted_at"]})
        run = ReadOnlyReplay({"request": lookup.get, "source_clock_formats": source_shape})
        key = "PA-2026-006179"
        self.assertIsNone(run.call("approve", key))
        self.assertEqual(run.trace, [])
        req = run.call("request", key)
        self.assertEqual(req["submitted_at"], "2026-02-14 15:46:52")
        self.assertEqual(run.call("source_clock_formats", req["source_system"]), [False])
        self.assertIsNone(run.call("request", key))
        print("\nPrior Auth S3:", key, "source B timestamps have no explicit zone; confirm upstream zone."
              " No due time or authorization decision issued.")

    def test_returns_slice2_runs_second_call_only_on_ambiguity(self):
        lookup = {r["rma_id"]: r for r in rows("returns", "returns.csv")}
        fixtures = [
            ("RMA-000009", {"label": "size", "quote": "wrong_size"}, None, "size"),
            ("RMA-000019", {"label": "breakage", "quote": "arrived broken"},
             {"label": "shipping_damage", "quote": "carrier crushed the box"}, "review"),
            ("RMA-000050", {"label": "other", "quote": ""}, None, "review"),
        ]
        calls, outcomes = [], {}
        for key, first, second, expected in fixtures:
            source = lookup[key]
            text = source["reason"] + "\n" + source["notes"]
            calls.append((key, "classify"))
            label = validated_label(text, first, {"size", "breakage", "shipping_damage", "other"})
            if label == "breakage":
                calls.append((key, "check shipping evidence"))
                label = validated_label(text, second, {"shipping_damage"})
            outcomes[key] = label
            self.assertEqual(label, expected)
        self.assertEqual(len(calls), 4)
        self.assertEqual(validated_label("wrong_size", None, {"size"}), "review")
        print("\nReturns S2: 4 simulated calls across 3 rows;", outcomes)

    def test_returns_slice3_checks_product_but_cannot_explain_breakage(self):
        lookup = {r["rma_id"]: r for r in rows("returns", "returns.csv")}
        products = {r["sku"]: r for r in rows("returns", "products.csv")}
        run = ReadOnlyReplay({"return": lookup.get, "product": products.get})
        ret = run.call("return", "RMA-000019")
        product = run.call("product", ret["sku"])
        self.assertEqual(ret["reason"], "arrived broken")
        self.assertEqual(product["sku"], "BT-240")
        self.assertIsNone(run.call("refund", ret["rma_id"]))
        self.assertEqual(len(run.trace), 2)
        print("\nReturns S3: RMA-000019 /", product["sku"],
              "- reported broken on arrival; inspect packing or carrier evidence; cause unconfirmed.")

    def test_ledger_slice2_flags_batch_descriptions_without_linking(self):
        bank = {r["bank_ref"]: r for r in rows("ledger-recon", "bank_feed.csv")}
        ids = ("BK10000686", "BK10006790")
        replies = ({"label": "possible_batch", "quote": "MULTI M003"},
                   {"label": "possible_batch", "quote": "STL-20260101-M021"})
        labels = [validated_label(bank[key]["description"], r, {"possible_batch"})
                  for key, r in zip(ids, replies)]
        self.assertEqual(labels, ["possible_batch", "review"])
        self.assertTrue(all("STL-" not in bank[key]["description"] for key in ids))
        print("\nLedger S2: BK10000686 possible M003 batch; BK10006790 review;"
              " no new settlement links.")

    def test_ledger_slice3_follows_exact_reference_does_not_move_money(self):
        bank = {r["bank_ref"]: r for r in rows("ledger-recon", "bank_feed.csv")}
        tx = rows("ledger-recon", "processor_transactions.csv")
        run = ReadOnlyReplay({"bank": bank.get,
                              "settlement": lambda key: [x for x in tx if x["settlement_id"] == key]})
        b = run.call("bank", "BK10001841")
        key = re.search(r"STL-\d{8}-M\d{3}", b["description"])[0]
        group = run.call("settlement", key)
        self.assertTrue(group and all(x["currency"] == "USD" for x in group))
        net = sum(Decimal(x["amount"]) - Decimal(x["fee"]) for x in group)
        posted = Decimal(b["amount"])
        self.assertEqual((net, posted), (Decimal("785.05"), Decimal("785.05")))
        self.assertIsNone(run.call("post", key))
        self.assertIsNone(run.call("settlement", key))
        print(f"\nLedger S3: {key}, processor ${net:.2f}, bank ${posted:.2f}, delta ${net-posted:.2f};"
              " evidence for this match only.")

    def test_ledger_slice3_leaves_multi_batch_unresolved(self):
        bank = {r["bank_ref"]: r for r in rows("ledger-recon", "bank_feed.csv")}
        tx = rows("ledger-recon", "processor_transactions.csv")
        run = ReadOnlyReplay({"bank": bank.get,
                              "merchant_settlements": lambda merchant: {
                                  x["settlement_id"] for x in tx if x["merchant_id"] == merchant
                              }})
        b = run.call("bank", "BK10000686")
        self.assertNotIn("STL-", b["description"])
        merchant = re.search(r"M\d{3}$", b["description"])[0]
        candidates = run.call("merchant_settlements", merchant)
        self.assertGreater(len(candidates), 1)
        self.assertIsNone(run.call("post", b["bank_ref"]))
        print(f"\nLedger S3: {b['bank_ref']} has a merchant hint but no exact settlement ID;"
              " request the processor's batch detail; no link made.")


if __name__ == "__main__":
    unittest.main()
