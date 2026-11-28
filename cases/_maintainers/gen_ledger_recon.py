#!/usr/bin/env python3
"""MAINTAINERS ONLY. Spoiler: this file describes the hidden data problems in the ledger-recon case.
Generates cases/ledger-recon/repo/records/* deterministically (fixed seed). Synthetic data only.
Usage: python3 cases/_maintainers/gen_ledger_recon.py [outdir]
"""
import csv
import json
import random
import sqlite3
import sys
from collections import defaultdict
from datetime import datetime, timedelta, date
from pathlib import Path

SEED = 20260331
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "ledger-recon/repo/records"
rng = random.Random(SEED)
START = datetime(2026, 1, 1)
END = datetime(2026, 3, 31, 23, 59, 59)
DST_START = datetime(2026, 3, 8, 7, 0, 0)   # 2am ET on Mar 8 = 07:00 UTC
STATEMENT_END = date(2026, 3, 31)

NAMES = ["Acme Outdoors", "Blue Heron Coffee", "Cobalt Bikes", "Dune Yoga", "Elm Street Books", "Fable Toys", "Granite Gear",
         "Harbor Seafood", "Iris Florals", "Juniper Home", "Kite Kitchen", "Lumen Lamps", "Maple Pet Supply", "Nimbus Cloud Tea",
         "Orchard Fruit Co", "Pine Peak Skis", "Quill Stationery", "Raven Records", "Sage Skincare", "Tidal Surf Shop"]


def merchants():
    out = []
    for i in range(1, 61):
        cur, country = "USD", "US"
        if i % 8 == 0:
            cur, country = "CAD", "CA"
        if i in (11, 23, 37, 52):
            cur, country = "EUR", "DE"
        if i in (14, 29, 44, 58):
            cur, country = "JPY", "JP"
        is_test = 1 if i in (5, 19, 33, 47, 60) else 0
        status, closed_at = "active", None
        if i in (7, 21, 35, 49, 56):
            status, closed_at = "closed", "2026-%02d-%02d" % (rng.choice([1, 2]), rng.randrange(5, 26))
        name = "Test Merchant %d" % i if is_test else "%s %d" % (NAMES[i % len(NAMES)], i)
        out.append({"merchant_id": "M%03d" % i, "name": name, "country": country, "currency": cur, "status": status,
                    "is_test": is_test, "opened_at": "2025-%02d-%02d" % (rng.randrange(1, 13), rng.randrange(1, 28)), "closed_at": closed_at})
    return out


def et_offset(utc):
    return -4 if utc >= DST_START else -5


def to_et(utc):
    return utc + timedelta(hours=et_offset(utc))


def fee_for(cur, amt):
    if cur == "JPY":
        return int(round(amt * 0.036))
    return int(round(amt * 0.029)) + 30


def hexid(n=8):
    return "".join(rng.choice("0123456789abcdef") for _ in range(n))


def fmt_amount(cur, minor):
    return str(minor) if cur == "JPY" else "%d.%02d" % (minor // 100, minor % 100)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ms = merchants()
    mcur = {m["merchant_id"]: m["currency"] for m in ms}
    mids = [m["merchant_id"] for m in ms]
    weights = [max(1, int(30 / (1 + i * 0.35))) + 1 for i in range(len(mids))]
    rng.shuffle(weights)
    closed = {m["merchant_id"]: m["closed_at"] for m in ms if m["closed_at"]}

    sales = []
    for _ in range(9000):
        mid = rng.choices(mids, weights=weights)[0]
        t = START + timedelta(seconds=rng.randrange(0, int((END - START).total_seconds()) - 3 * 86400))
        if mid in closed and t.strftime("%Y-%m-%d") > closed[mid] and rng.random() < 0.85:
            t = datetime.strptime(closed[mid], "%Y-%m-%d") - timedelta(seconds=rng.randrange(3600, 86400 * 20))   # mostly stops at close
            t = max(t, START + timedelta(seconds=rng.randrange(0, 86400 * 10)))
        cur = mcur[mid]
        amt = rng.randrange(500, 80000) if cur == "JPY" else rng.choice([rng.randrange(500, 6000), rng.randrange(1500, 30000), rng.randrange(8000, 90000)])
        sales.append({"mid": mid, "t": t, "cur": cur, "amt": amt, "ref": "ord_" + hexid(), "fee": fee_for(cur, amt), "idem": "idem_" + hexid(12)})
    sales.sort(key=lambda s: (s["t"], s["ref"]))
    for i, s in enumerate(sales):
        s["txn"] = "txn_%06d" % (i + 1)

    refunds = []
    for s in rng.sample(sales, 720):
        t = s["t"] + timedelta(days=rng.randrange(1, 21), seconds=rng.randrange(0, 80000))
        if t > END:
            continue
        amt = s["amt"] if rng.random() < 0.7 else max(100, s["amt"] // rng.choice([2, 3, 4]))
        refunds.append({"mid": s["mid"], "t": t, "cur": s["cur"], "amt": amt, "ref": s["ref"], "idem": "idem_" + hexid(12)})
    refunds.sort(key=lambda r: (r["t"], r["ref"]))
    for i, r in enumerate(refunds):
        r["txn"] = "txn_r%05d" % (i + 1)

    # ---- settlement grouping (17:00 ET cutoff) ----
    def settle_date(t):
        et = to_et(t)
        d = et.date()
        if et.hour >= 17:
            d = d + timedelta(days=1)
        return d

    groups = defaultdict(lambda: {"sales": [], "refunds": []})
    for s in sales:
        s["sd"] = settle_date(s["t"])
        groups[(s["mid"], s["sd"])]["sales"].append(s)
    for r in refunds:
        r["sd"] = settle_date(r["t"])
        groups[(r["mid"], r["sd"])]["refunds"].append(r)

    def sid(mid, d):
        return "STL-%s-%s" % (d.strftime("%Y%m%d"), mid)

    # ---- processor csv ----
    proc_rows = []

    def proc_ts(t, cur):
        if cur == "JPY":
            return (t + timedelta(hours=9)).strftime("%Y-%m-%d %H:%M:%S") + "+09:00"
        r = rng.random()
        if r < 0.6:
            return t.strftime("%Y-%m-%dT%H:%M:%SZ")
        off = et_offset(t)
        return (t + timedelta(hours=off)).strftime("%Y-%m-%d %H:%M:%S") + "%+03d:00" % off

    def proc_ref(ref):
        r = rng.random()
        if r < 0.06:
            return ref.upper()
        if r < 0.11:
            return "PAY-" + ref
        if r < 0.13:
            return ref + "  "
        if r < 0.15:
            return ref[4:]
        return ref

    skip_ledger = set(rng.sample(range(len(sales)), 45))     # processor has it, ledger never got it
    for s in sales:
        proc_rows.append({"txn_id": s["txn"], "merchant_id": s["mid"], "reference": proc_ref(s["ref"]), "txn_type": "sale",
                          "amount": fmt_amount(s["cur"], s["amt"]), "fee": fmt_amount(s["cur"], s["fee"]), "currency": s["cur"],
                          "processed_at": proc_ts(s["t"], s["cur"]), "settlement_id": sid(s["mid"], s["sd"])})
    for r in refunds:
        proc_rows.append({"txn_id": r["txn"], "merchant_id": r["mid"], "reference": proc_ref(r["ref"]), "txn_type": "refund",
                          "amount": fmt_amount(r["cur"], r["amt"]), "fee": fmt_amount(r["cur"], 0), "currency": r["cur"],
                          "processed_at": proc_ts(r["t"], r["cur"]), "settlement_id": sid(r["mid"], r["sd"])})
    proc_rows.sort(key=lambda r: (r["txn_id"]))
    resent = [dict(r) for r in rng.sample(proc_rows, int(len(proc_rows) * 0.02))]   # batch re-sent: identical rows
    proc_rows.extend(resent)

    # ---- ledger ----
    led = []

    def ts(t):
        t = t + timedelta(seconds=rng.randrange(0, 90))
        return t.strftime("%Y-%m-%dT%H:%M:%SZ") if rng.random() > 0.02 else t.strftime("%Y-%m-%d %H:%M:%S")

    for i, s in enumerate(sales):
        if i in skip_ledger:
            continue
        mid = s["mid"] if rng.random() > 0.007 else None
        led.append(dict(merchant_id=mid, reference=s["ref"], entry_type="payment", amount_cents=s["amt"], currency=s["cur"], created_at=ts(s["t"]), idempotency_key=s["idem"], _t=s["t"]))
        led.append(dict(merchant_id=s["mid"], reference=s["ref"] + "-fee", entry_type="fee", amount_cents=-s["fee"], currency=s["cur"], created_at=ts(s["t"]), idempotency_key=None, _t=s["t"]))
    for r in refunds:
        led.append(dict(merchant_id=r["mid"], reference=r["ref"] + "-rf1", entry_type="refund", amount_cents=-r["amt"], currency=r["cur"], created_at=ts(r["t"]), idempotency_key=r["idem"], _t=r["t"]))
    # double posted payments (same idempotency key, same reference)
    for e in rng.sample([x for x in led if x["entry_type"] == "payment"], 90):
        d = dict(e)
        d["created_at"] = ts(e["_t"] + timedelta(seconds=rng.randrange(1, 300)))
        led.append(d)
    # ledger-only payments (no processor record)
    for _ in range(35):
        mid = rng.choice(mids)
        t = START + timedelta(seconds=rng.randrange(0, int((END - START).total_seconds())))
        amt = rng.randrange(800, 40000)
        led.append(dict(merchant_id=mid, reference="ord_" + hexid(), entry_type="payment", amount_cents=amt, currency=mcur[mid], created_at=ts(t), idempotency_key="idem_" + hexid(12), _t=t))

    # ---- settlements, ledger payouts, bank ----
    def next_business(d):
        d = d + timedelta(days=1)
        while d.weekday() >= 5:
            d += timedelta(days=1)
        return d

    deposits = []   # (mid, posted_date, value_date, net, settlement_ids)
    for (mid, sd), g in sorted(groups.items()):
        cur = mcur[mid]
        net = sum(s["amt"] - s["fee"] for s in g["sales"]) - sum(r["amt"] for r in g["refunds"])
        posted = next_business(sd)
        pay_t = datetime.combine(posted, datetime.min.time()) + timedelta(hours=14)
        led.append(dict(merchant_id=mid, reference=sid(mid, sd), entry_type="payout", amount_cents=-net, currency=cur, created_at=ts(pay_t), idempotency_key=None, _t=pay_t))
        deposits.append({"mid": mid, "cur": cur, "posted": posted, "value": sd, "net": net, "sid": sid(mid, sd)})

    bank = []
    by_post = defaultdict(list)
    for d in deposits:
        by_post[(d["mid"], d["posted"])].append(d)
    bn = 0

    def bref():
        nonlocal bn
        bn += 1
        return "BK%08d" % (10000000 + bn * 7)

    def desc(sid_):
        r = rng.random()
        if r < 0.90:
            return "LARKSPUR SETTLE " + sid_
        if r < 0.96:
            return "ACH CREDIT LARKSPUR PAYMENTS"
        return ("larkspur settle " + sid_)[:30]

    lost = set(rng.sample(range(len(deposits)), 8))
    idx = {id(d): i for i, d in enumerate(deposits)}
    for (mid, posted), ds in sorted(by_post.items()):
        if posted > STATEMENT_END:
            continue
        ds = [d for d in ds if idx[id(d)] not in lost]
        if not ds:
            continue
        combined = len(ds) > 1 and rng.random() < 0.6
        groups_out = [ds] if combined else [[d] for d in ds]
        for grp in groups_out:
            amt = sum(d["net"] for d in grp)
            if len(grp) == 1 and rng.random() < 0.012:
                amt -= fee_for(grp[0]["cur"], 1500)     # a fee deducted a second time
            d0 = grp[0]
            text = "LARKSPUR SETTLE MULTI " + mid if len(grp) > 1 else desc(d0["sid"])
            bank.append({"bank_ref": bref() if rng.random() > 0.01 else "", "posted_date": posted.strftime("%m/%d/%Y"),
                         "value_date": d0["value"].isoformat() if rng.random() > 0.15 else "",
                         "amount": ("(%s)" % fmt_amount(d0["cur"], -amt)) if amt < 0 else fmt_amount(d0["cur"], amt),
                         "description": text, "_t": posted})
    for _ in range(25):   # chargebacks and adjustments: negative amounts with no ledger counterpart
        mid = rng.choice(mids)
        p = date(2026, 1, 5) + timedelta(days=rng.randrange(0, 85))
        bank.append({"bank_ref": bref(), "posted_date": p.strftime("%m/%d/%Y"), "value_date": "",
                     "amount": "(%s)" % fmt_amount(mcur[mid], rng.randrange(1500, 60000) if mcur[mid] != "JPY" else rng.randrange(2000, 70000)),
                     "description": "CHARGEBACK " + hexid(6).upper(), "_t": p})
    for b in rng.sample(bank, 20):    # the bank feed repeated a row
        bank.append(dict(b))
    bank.sort(key=lambda b: (b["_t"], b["bank_ref"], b["amount"]))

    # ---- write ----
    led.sort(key=lambda e: (e["_t"], e["reference"], e["entry_type"]))
    path = OUT / "ledger.db"
    if path.exists():
        path.unlink()
    c = sqlite3.connect(str(path))
    c.execute("PRAGMA journal_mode=DELETE")
    c.execute("CREATE TABLE ledger_entries (entry_id INTEGER PRIMARY KEY, merchant_id TEXT, reference TEXT NOT NULL, entry_type TEXT NOT NULL,"
              " amount_cents INTEGER NOT NULL, currency TEXT NOT NULL, created_at TEXT NOT NULL, idempotency_key TEXT)")
    c.executemany("INSERT INTO ledger_entries(entry_id, merchant_id, reference, entry_type, amount_cents, currency, created_at, idempotency_key) VALUES (?,?,?,?,?,?,?,?)",
                  [(i + 1, e["merchant_id"], e["reference"], e["entry_type"], e["amount_cents"], e["currency"], e["created_at"], e["idempotency_key"]) for i, e in enumerate(led)])
    c.commit()
    c.execute("VACUUM")
    c.close()
    json.dump(ms, open(OUT / "merchants.json", "w"), indent=1, sort_keys=True)
    with open(OUT / "processor_transactions.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(proc_rows[0].keys()), lineterminator="\n")
        w.writeheader(); w.writerows(proc_rows)
    with open(OUT / "bank_feed.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["bank_ref", "posted_date", "value_date", "amount", "description"], lineterminator="\n")
        w.writeheader()
        for b in bank:
            w.writerow({k: b[k] for k in ["bank_ref", "posted_date", "value_date", "amount", "description"]})
    print("wrote %s: %d merchants, %d ledger entries, %d processor rows, %d bank rows, %d settlements" % (OUT, len(ms), len(led), len(proc_rows), len(bank), len(deposits)))


if __name__ == "__main__":
    main()
