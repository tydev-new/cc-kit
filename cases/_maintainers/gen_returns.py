#!/usr/bin/env python3
"""MAINTAINERS ONLY. Spoiler: this file describes the hidden data problems in the returns case.
Generates cases/returns/repo/records/* deterministically (fixed seed). Synthetic data only.
Usage: python3 cases/_maintainers/gen_returns.py [outdir]
"""
import csv
import json
import random
import sys
from datetime import datetime, timedelta
from pathlib import Path

SEED = 20260331
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "returns/repo/records"
rng = random.Random(SEED)

CATS = {"Jackets": (9000, 32000), "Boots": (8000, 25000), "Packs": (6000, 28000), "Tents": (15000, 62000),
        "Base layers": (3000, 9500), "Accessories": (900, 5500)}
FIRST = "Ana Ben Carla Dev Elena Frank Grace Hiro Ines Jon Kira Luis Maya Noah Omar Priya Quinn Rosa Sam Tara".split()
LAST = "Rivera Okafor Nguyen Patel Smith Garcia Kim Johnson Brown Lopez Chen Davis Singh Martin Clark Lewis".split()
START = datetime(2025, 10, 1)
END = datetime(2026, 3, 31, 23, 59, 59)
BAD_SKU = "BT-240"


def products():
    rows = []
    n = 0
    for cat, (lo, hi) in CATS.items():
        prefix = {"Jackets": "JK", "Boots": "BT", "Packs": "PK", "Tents": "TN", "Base layers": "BL", "Accessories": "AC"}[cat]
        for i in range(1, 51):
            sku = "%s-%d" % (prefix, 100 + i * 4 - 4 + (0 if prefix != "BT" else 0))
            price = (rng.randrange(lo, hi) // 100) * 100 + 99 - (99 if rng.random() < 0.5 else 0)
            rows.append({"sku": sku, "name": "%s %s %d" % (rng.choice(["Ridge", "Summit", "Alder", "Cedar", "Basin", "Harbor"]), cat[:-1] if cat.endswith("s") else cat, i),
                         "category": cat, "price_usd": "%.2f" % (price / 100),
                         "final_sale": "1" if rng.random() < 0.08 else "0",
                         "status": "discontinued" if rng.random() < 0.07 else "active"})
    # make sure the bad-batch SKU exists, is a boot, and is not final sale
    for r in rows:
        if r["sku"] == BAD_SKU:
            r.update(name="Ridgeline Boot", category="Boots", price_usd="189.00", final_sale="0", status="active")
    assert any(r["sku"] == BAD_SKU for r in rows), "bad sku missing"
    return rows


def customers():
    out = []
    for i in range(1, 1501):
        r = rng.random()
        status, merged = "active", None
        if r < 0.04:
            status = "closed"
        elif r < 0.07:
            status = "merged"
            merged = "C%05d" % rng.randrange(1, 1501)
            if merged == "C%05d" % i:
                merged = "C00001"
        first, last = rng.choice(FIRST), rng.choice(LAST)
        out.append({"customer_id": "C%05d" % i, "email": "%s.%s%d@example.com" % (first.lower(), last.lower(), i),
                    "name": "%s %s" % (first, last), "tier": rng.choices(["standard", "rewards", "pro"], weights=[70, 22, 8])[0],
                    "country": "CA" if rng.random() < 0.12 else "US", "account_status": status, "merged_into": merged})
    return out


def rnd_time():
    return START + timedelta(seconds=rng.randrange(0, int((END - START).total_seconds()) - 86400 * 3))


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    prods = products()
    price = {p["sku"]: int(round(float(p["price_usd"]) * 100)) for p in prods}
    skus = [p["sku"] for p in prods]
    custs = customers()
    heavy_emails = ["%s%d@example.org" % (rng.choice(FIRST).lower(), rng.randrange(10, 99)) for _ in range(18)]

    orders, order_meta = [], {}
    oid = 100000

    def make_order(cust_id, email, heavy=False):
        nonlocal oid
        oid += 1
        placed = rnd_time()
        cad = rng.random() < 0.12
        lines = []
        for k in range(rng.choices([1, 2, 3], weights=[65, 25, 10])[0]):
            sku = rng.choice(skus) if rng.random() > 0.12 else BAD_SKU
            unit = price[sku]
            if cad:
                unit = int(round(unit * 1.35 / 100)) * 100 + 99 - 99
            lines.append({"line_id": "HP-%d-%d" % (oid, k + 1), "sku": sku, "qty": rng.choices([1, 2, 3], weights=[78, 17, 5])[0], "unit_price_cents": unit})
        sub = sum(l["qty"] * l["unit_price_cents"] for l in lines)
        code, disc = None, 0
        if rng.random() < 0.25:
            code, pct = rng.choice([("WELCOME15", 15), ("FALL20", 20), ("PRO10", 10), ("OUTLET25", 25)])
            disc = sub * pct // 100
        o = {"order_id": "HP-%d" % oid, "customer_id": cust_id, "email": email, "placed_at": placed.strftime("%Y-%m-%dT%H:%M:%SZ"),
             "currency": "CAD" if cad else "USD", "discount_code": code, "discount_cents": disc, "lines": lines,
             "total_cents": sub - disc, "status": "delivered"}
        orders.append(o)
        order_meta[o["order_id"]] = (placed, heavy)
        return o

    for _ in range(4600):
        r = rng.random()
        if r < 0.05:
            c = None
            email = "guest%d@example.net" % rng.randrange(1000, 9999)
            make_order(None, email)
        else:
            c = rng.choice(custs)
            make_order(c["customer_id"], c["email"])
    for e in heavy_emails:   # serial returners checking out as guests, with email variants
        for _ in range(rng.randrange(8, 21)):
            v = e
            x = rng.random()
            if x < 0.25:
                v = e.upper()
            elif x < 0.45:
                v = e.replace("@", "+%d@" % rng.randrange(1, 9))
            elif x < 0.6:
                v = " " + e
            make_order(None, v, heavy=True)
    rng.shuffle(orders)
    orders.sort(key=lambda o: o["order_id"])

    prod_by_sku = {p["sku"]: p for p in prods}
    returns = []
    rid = 0
    for o in orders:
        placed, heavy = order_meta[o["order_id"]]
        for line in o["lines"]:
            p_ret = 0.10
            if heavy:
                p_ret = 0.75
            reason_pool = ["SIZE", "SIZE", "DEFECT", "NOT_AS_DESC", "CHANGED_MIND", "CHANGED_MIND", "DAMAGED_SHIP"]
            if line["sku"] == BAD_SKU and placed >= datetime(2026, 1, 15):
                p_ret = 0.50
                reason_pool = ["DEFECT"] * 8 + ["SIZE", "CHANGED_MIND"]
            if rng.random() > p_ret:
                continue
            rid += 1
            qty = rng.randint(1, line["qty"]) if rng.random() < 0.9 else line["qty"] + 1   # a few exceed what was bought
            days = int(rng.gauss(14, 8)) if rng.random() < 0.9 else rng.randrange(30, 70)
            received = placed + timedelta(days=max(2, days), hours=rng.randrange(0, 24))
            if received > END:
                continue
            wms = rng.choice(["WMS1", "WMS2"])
            reason = rng.choice(reason_pool)
            x = rng.random()
            if x < 0.20:
                reason = {"SIZE": "wrong_size", "DEFECT": "defective", "NOT_AS_DESC": "not as pictured", "CHANGED_MIND": "didnt_like", "DAMAGED_SHIP": "arrived broken"}[reason]
            elif x < 0.28:
                reason = rng.choice(["too small", "zipper broke", "gift, no longer needed", "color different", "SEE NOTES"])
            elif x < 0.30:
                reason = ""
            # what the warehouse actually refunded: line price, discount ignored, in the order's currency
            refund_cents = line["unit_price_cents"] * qty
            if o["discount_cents"] and rng.random() < 0.35:
                share = o["discount_cents"] * (line["unit_price_cents"] * line["qty"]) // max(1, sum(l["qty"] * l["unit_price_cents"] for l in o["lines"]))
                refund_cents = max(0, line["unit_price_cents"] * qty - share * qty // line["qty"])
            if wms == "WMS1":
                refund = str(refund_cents)
                rdate = received.strftime("%Y-%m-%d")
            else:
                refund = rng.choice(["${:,.2f}", "{:.2f}"]).format(refund_cents / 100)
                rdate = received.strftime("%m/%d/%Y")
            if rng.random() < 0.005:
                rdate = rdate.replace("2026", "2025")   # year typo: received before it was ordered
            sku = line["sku"]
            y = rng.random()
            if y < 0.02:
                sku = sku.lower()
            elif y < 0.04:
                sku = sku + " "
            note = ""
            if prod_by_sku[line["sku"]]["final_sale"] == "1":
                note = "CS exception approved"
            elif days > 30 and rng.random() < 0.5:
                note = "CS exception approved"
            cond = rng.choices(["new", "used", "damaged"], weights=[60, 28, 12])[0]
            returns.append({"rma_id": "RMA-%06d" % rid, "order_id": o["order_id"], "line_id": line["line_id"], "sku": sku,
                            "qty": qty, "reason": reason, "received_date": rdate, "refund_amount": refund, "wms": wms,
                            "condition": cond, "notes": note})
    # duplicates: the warehouse scanned a parcel twice (same rma), or issued a second RMA for the same line
    dups = []
    for r in rng.sample(returns, int(len(returns) * 0.03)):
        dups.append(dict(r))
    for r in rng.sample(returns, int(len(returns) * 0.015)):
        d = dict(r)
        rid += 1
        d["rma_id"] = "RMA-%06d" % rid
        dups.append(d)
    returns.extend(dups)
    # returns that point at orders that do not exist (typos in manual entry)
    for r in rng.sample(returns, int(len(returns) * 0.012)):
        r["order_id"] = "HP-%d" % rng.randrange(900000, 999999)
    returns.sort(key=lambda r: (r["rma_id"], r["order_id"]))

    with open(OUT / "products.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(prods[0].keys()), lineterminator="\n")
        w.writeheader(); w.writerows(prods)
    json.dump(custs, open(OUT / "customers.json", "w"), indent=1, sort_keys=True)
    json.dump(orders, open(OUT / "orders.json", "w"), indent=1, sort_keys=True)
    with open(OUT / "returns.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(returns[0].keys()), lineterminator="\n")
        w.writeheader(); w.writerows(returns)
    print("wrote %s: %d products, %d customers, %d orders, %d return rows" % (OUT, len(prods), len(custs), len(orders), len(returns)))


if __name__ == "__main__":
    main()
