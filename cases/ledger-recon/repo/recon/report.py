"""Text report. Pattern: a pure function from query results to a string. The CLI prints it."""
from __future__ import annotations

from . import matching


def fmt(cents: int) -> str:
    sign = "-" if cents < 0 else ""
    cents = abs(cents)
    return "%s%s.%02d" % (sign, format(cents // 100, ","), cents % 100)


def reconciliation_report(conn) -> str:
    total_payments = conn.execute("SELECT COUNT(*) FROM ledger_entries WHERE entry_type = 'payment'").fetchone()[0]
    unmatched = matching.unmatched_ledger(conn)
    lines = ["Reconciliation report", "=====================", "Ledger payments: %d" % total_payments,
             "Unmatched against processor: %d" % len(unmatched), ""]
    lines.append("Merchant summary (minor units shown as major)")
    for r in matching.merchant_summary(conn)[:12]:
        lines.append("  %-8s %-24s %-4s pay %14s  refund %12s  fee %10s" % (
            r["merchant_id"], r["name"][:24], r["currency"], fmt(r["payments_cents"]), fmt(r["refunds_cents"]), fmt(r["fees_cents"])))
    lines.append("")
    lines.append("First unmatched payments")
    for r in unmatched[:10]:
        lines.append("  %s %-8s %-18s %10s %s" % (r["entry_id"], r["merchant_id"], r["reference"], fmt(r["amount_cents"]), r["created_at"]))
    return "\n".join(lines)
