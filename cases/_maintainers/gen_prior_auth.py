#!/usr/bin/env python3
"""MAINTAINERS ONLY. Spoiler: this file describes the hidden data problems in the prior-auth case.
Generates cases/prior-auth/repo/records/* deterministically (fixed seed). Synthetic data, no real people.
Usage: python3 cases/_maintainers/gen_prior_auth.py [outdir]
"""
import csv
import json
import random
import sys
from datetime import date, datetime, timedelta
from pathlib import Path

SEED = 20260331
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent / "prior-auth/repo/records"
rng = random.Random(SEED)

FIRST = "Ana Ben Carla Dev Elena Frank Grace Hiro Ines Jon Kira Luis Maya Noah Omar Priya Quinn Rosa Sam Tara Uma Victor Wen Xavi Yara Zane".split()
LAST = "Rivera Okafor Nguyen Patel Smith Garcia Kim Johnson Brown Lopez Chen Davis Singh Martin Clark Lewis Young Hall Allen Wright".split()
AS_OF = date(2026, 3, 31)


def npi_for(base9):
    digits = [int(c) for c in "80840" + base9]
    total = 0
    for i, d in enumerate(reversed(digits)):
        # check digit is appended, so the first doubled digit is the one next to it
        if i % 2 == 0:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return base9 + str((10 - total % 10) % 10)


def luhn_ok(npi):
    digits = [int(c) for c in "80840" + npi]
    total = 0
    for i, d in enumerate(reversed(digits)):
        if i % 2 == 1:
            d *= 2
            if d > 9:
                d -= 9
        total += d
    return total % 10 == 0


# ---- policy -------------------------------------------------------------
PROCS = [
    ("72148", "MRI lumbar spine without contrast", True, 18, None, ["M54", "M51", "M48"], 6),
    ("72141", "MRI cervical spine without contrast", True, 18, None, ["M54", "M50", "M47"], 6),
    ("73721", "MRI knee without contrast", True, 12, None, ["M17", "M23", "S83", "M25"], 4),
    ("70553", "MRI brain with and without contrast", True, 0, None, ["G43", "G40", "R51", "C71"], None),
    ("27447", "Total knee arthroplasty", True, 18, None, ["M17"], 12),
    ("29881", "Knee arthroscopy with meniscectomy", True, 14, 75, ["M23", "S83"], 6),
    ("97110", "Therapeutic exercise", False, None, None, [], None),
    ("95810", "Polysomnography, attended", True, 6, None, ["G47", "R06"], None),
    ("64483", "Lumbar epidural steroid injection", True, 18, None, ["M54", "M51", "M48"], 6),
    ("43239", "EGD with biopsy", True, None, None, ["K21", "K29", "R10", "D50"], None),
    ("J0585", "Botulinum toxin type A, per unit", True, 2, None, ["G43", "G24", "G80", "L74"], None),
    ("90837", "Psychotherapy, 60 minutes", False, 4, None, [], None),
]
DX = {
    "M54": ["M54.16", "M54.17", "M54.5", "M54.2"], "M51": ["M51.26", "M51.16"], "M48": ["M48.061"],
    "M50": ["M50.30"], "M47": ["M47.812"], "M17": ["M17.11", "M17.12", "M17.0"], "M23": ["M23.205", "M23.221"],
    "S83": ["S83.241A"], "M25": ["M25.561", "M25.562"], "G43": ["G43.909", "G43.709"], "G40": ["G40.909"],
    "R51": ["R51.9"], "C71": ["C71.9"], "G47": ["G47.33", "G47.00"], "R06": ["R06.83"], "K21": ["K21.9"],
    "K29": ["K29.70"], "R10": ["R10.13"], "D50": ["D50.9"], "G24": ["G24.3"], "G80": ["G80.9"], "L74": ["L74.510"],
    "E11": ["E11.9", "E11.65"], "I10": ["I10"], "J45": ["J45.909"], "F41": ["F41.1"], "F32": ["F32.9"],
}
OTHER_DX = ["E11", "I10", "J45", "F41", "F32"]


def policy():
    procs = []
    for cpt, desc, auth, mn, mx, pref, cons in PROCS:
        procs.append({"cpt": cpt, "description": desc, "requires_auth": auth, "min_age": mn, "max_age": mx,
                      "allowed_dx_prefixes": pref, "min_conservative_weeks": cons,
                      "standard_sla_days": 14, "urgent_sla_hours": 72})
    return {"version": "2026-01", "procedures": procs}


# ---- providers ----------------------------------------------------------
def providers():
    out = []
    specs = ["Orthopedics", "Neurology", "Radiology", "Gastroenterology", "Sleep Medicine", "Psychiatry", "Pain Management", "Internal Medicine"]
    for i in range(220):
        base9 = "%09d" % (100000000 + rng.randrange(0, 899999999))
        npi = npi_for(base9)
        assert luhn_ok(npi)
        out.append({
            "npi": npi,
            "name": "Dr. %s %s" % (rng.choice(FIRST), rng.choice(LAST)),
            "specialty": rng.choice(specs),
            "network_status": "in-network" if rng.random() > 0.15 else "out-of-network",
            "npi_status": "deactivated" if rng.random() < 0.06 else "active",
        })
    return out


# ---- members ------------------------------------------------------------
def fmt_dob(d):
    r = rng.random()
    if r < 0.70:
        return d.isoformat()
    if r < 0.95:
        return d.strftime("%m/%d/%Y")
    if r < 0.97:
        return d.strftime("%Y%m%d")
    return ""


def members():
    rows = []
    for i in range(1, 1801):
        dob = date(1935, 1, 1) + timedelta(days=rng.randrange(0, 365 * 87))
        eff = date(2015, 1, 1) + timedelta(days=rng.randrange(0, 365 * 10))
        r = rng.random()
        status, term = "active", ""
        if r < 0.07:
            status = "terminated"
            term = (AS_OF - timedelta(days=rng.randrange(20, 700))).isoformat()
        elif r < 0.13:
            # status was never updated: still "active" although coverage ended before the snapshot
            term = (AS_OF - timedelta(days=rng.randrange(20, 400))).isoformat()
        elif r < 0.16:
            status = "pending"
        rows.append({"member_id": "M%06d" % i, "first_name": rng.choice(FIRST), "last_name": rng.choice(LAST),
                     "dob": fmt_dob(dob), "plan": rng.choice(["PPO-GOLD", "HMO-SILVER", "MCAID-A"]),
                     "status": status, "effective_date": eff.isoformat(), "term_date": term, "_dob": dob})
    # re-enrolled people: same name and dob under a new member id
    for j in range(25):
        src = rows[rng.randrange(0, 1500)]
        i = len(rows) + 1
        rows.append(dict(src, member_id="M%06d" % i, status="active", term_date="", effective_date="2025-01-01"))
    return rows


# ---- requests -----------------------------------------------------------
def messy_dx(code):
    r = rng.random()
    if r < 0.62:
        return code
    if r < 0.88:
        return code.replace(".", "")
    if r < 0.95:
        return code.lower()
    if r < 0.98:
        return " " + code
    return ""


def fmt_npi(npi):
    r = rng.random()
    if r < 0.90:
        return npi
    if r < 0.95:
        return npi[:3] + "-" + npi[3:6] + "-" + npi[6:]
    if r < 0.98:
        return " " + npi
    return npi[:-1] + str((int(npi[-1]) + 3) % 10)  # broken check digit


def requests_and_past(mem, provs):
    cpts = [p for p in PROCS if p[0] != "90837"]
    reqs = []
    n = 6000
    start = date(2026, 1, 1)
    for i in range(1, n + 1):
        p = rng.choice(cpts)
        cpt, _, auth, mn, mx, pref, cons = p
        m = rng.choice(mem)
        prov = rng.choice(provs)
        svc = start + timedelta(days=rng.randrange(0, 88))
        # most requests have a matching diagnosis; some do not
        if pref and rng.random() < 0.84:
            fam = rng.choice(pref)
        else:
            fam = rng.choice(OTHER_DX)
        dx = rng.choice(DX.get(fam, [fam + ".9"]))
        priority = "urgent" if rng.random() < 0.12 else "standard"
        # submitted a few days before the service date
        sub_local = datetime.combine(svc - timedelta(days=rng.randrange(1, 12)), datetime.min.time()) + timedelta(seconds=rng.randrange(0, 86400))
        src = rng.choices(["A", "B", "C"], weights=[60, 30, 10])[0]
        amount_dollars = rng.choice([180, 340, 950, 1250, 1800, 2400, 5200, 18500, 32000]) + rng.randrange(0, 100)
        if src == "A":
            submitted = sub_local.strftime("%Y-%m-%dT%H:%M:%SZ")          # UTC
            billed = str(amount_dollars * 100)                            # cents
        elif src == "B":
            submitted = (sub_local).strftime("%Y-%m-%d %H:%M:%S")         # Central time, no zone marker
            billed = "${:,.2f}".format(amount_dollars)                    # dollars
        else:
            submitted = str(int(sub_local.replace(tzinfo=None).timestamp()))   # epoch seconds (naive)
            billed = "%.2f" % amount_dollars                              # dollars
        weeks = ""
        if cons:
            if rng.random() < 0.80:
                weeks = str(rng.choice([0, 2, 4, 6, 6, 8, 8, 10, 12, 16]))
        else:
            if rng.random() < 0.2:
                weeks = str(rng.choice([0, 4, 8]))
        docs = rng.choices(["Y", "N", ""], weights=[70, 22, 8])[0]
        member_id = m["member_id"]
        r = rng.random()
        if r < 0.01:
            member_id = "M9%05d" % rng.randrange(0, 99999)   # not in the member file
        elif r < 0.025:
            member_id = member_id.lower()
        cpt_out = cpt
        if cpt.isdigit() and rng.random() < 0.02:
            cpt_out = cpt + ".0"       # spreadsheet export artifact
        reqs.append({
            "request_id": "PA-2026-%06d" % i, "member_id": member_id, "provider_npi": fmt_npi(prov["npi"]),
            "cpt": cpt_out, "icd10": messy_dx(dx), "priority": priority, "submitted_at": submitted,
            "service_date": svc.isoformat() if rng.random() > 0.01 else svc.strftime("%m/%d/%Y"),
            "billed_amount": billed, "conservative_therapy_weeks": weeks, "docs_attached": docs,
            "source_system": src,
        })
    # duplicates: resubmitted for the same member, code and date, a day or two later; and a few exact repeats
    extra = []
    for r in rng.sample(reqs, 240):
        d = dict(r)
        d["request_id"] = "PA-2026-%06d" % (n + len(extra) + 1)
        extra.append(d)
    for r in rng.sample(reqs, 40):
        extra.append(dict(r))   # same request_id again
    reqs.extend(extra)
    rng.shuffle(reqs)
    return reqs


def past_decisions(mem, provs):
    out = []
    start = date(2025, 10, 1)
    reasons_overturn = {"missing_docs": 0.55, "dx_mismatch": 0.14, "age_limit": 0.04, "not_covered": 0.06,
                        "out_of_network": 0.20, "duplicate": 0.01}
    cpts = [p for p in PROCS if p[3] is not None or p[0] == "43239"]
    for i in range(1, 4501):
        p = rng.choice(cpts)
        d0 = start + timedelta(days=rng.randrange(0, 90))
        prio = "urgent" if rng.random() < 0.12 else "standard"
        docs = rng.choices(["Y", "N"], weights=[75, 25])[0]
        weeks = rng.choice(["", "0", "4", "6", "8", "12"])
        decision, reason, appeal = "approved", "", ""
        r = rng.random()
        if r < 0.27:
            decision = "denied"
            reason = rng.choices(list(reasons_overturn), weights=[34, 24, 8, 14, 12, 8])[0]
            if rng.random() < 0.45:
                appeal = "overturned" if rng.random() < reasons_overturn[reason] else "upheld"
        elif r < 0.37:
            decision = "pended"
        hours = int(rng.gauss(52 if prio == "standard" else 41, 22))
        hours = max(2, hours)
        if prio == "urgent" and rng.random() < 0.18:
            hours += rng.randrange(30, 90)   # urgent requests that overran the 72 hour window
        out.append({"request_id": "PA-2025-%06d" % i, "cpt": p[0], "icd10": rng.choice(DX[rng.choice(p[5])] if p[5] else ["Z00.00"]),
                    "priority": prio, "docs_attached": docs, "conservative_therapy_weeks": weeks,
                    "decision": decision, "denial_reason": reason, "appeal_outcome": appeal,
                    "hours_to_decide": hours, "decided_on": (d0 + timedelta(days=hours // 24)).isoformat(),
                    "reviewer": rng.choice(["rn_alvarez", "rn_chen", "rn_dube", "rn_evans", "md_foster"])})
    return out


def write_csv(path, rows, fields):
    with open(path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=fields, lineterminator="\n")
        w.writeheader()
        for r in rows:
            w.writerow({k: r[k] for k in fields})


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    pol = policy()
    provs = providers()
    mem = members()
    reqs = requests_and_past(mem, provs)
    past = past_decisions(mem, provs)
    json.dump(pol, open(OUT / "policy_rules.json", "w"), indent=1, sort_keys=True)
    json.dump(provs, open(OUT / "providers.json", "w"), indent=1, sort_keys=True)
    write_csv(OUT / "members.csv", mem, ["member_id", "first_name", "last_name", "dob", "plan", "status", "effective_date", "term_date"])
    write_csv(OUT / "requests.csv", reqs, ["request_id", "member_id", "provider_npi", "cpt", "icd10", "priority", "submitted_at", "service_date", "billed_amount", "conservative_therapy_weeks", "docs_attached", "source_system"])
    write_csv(OUT / "past_decisions.csv", past, ["request_id", "cpt", "icd10", "priority", "docs_attached", "conservative_therapy_weeks", "decision", "denial_reason", "appeal_outcome", "hours_to_decide", "decided_on", "reviewer"])
    print("wrote %s: %d members, %d providers, %d requests, %d past decisions" % (OUT, len(mem), len(provs), len(reqs), len(past)))


if __name__ == "__main__":
    main()
