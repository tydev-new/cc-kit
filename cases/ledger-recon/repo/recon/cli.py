"""Command line.

  python3 -m recon.cli build     create work/recon.db from the records (rebuilds from scratch)
  python3 -m recon.cli report    print the reconciliation report
  python3 -m recon.cli sql FILE  run a .sql file against work/recon.db and print rows
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from . import config, db
from .importers.bank import import_bank
from .importers.ledger import import_ledger
from .importers.merchants import import_merchants
from .importers.processor import import_processor
from .report import reconciliation_report


def build(records_dir: Path, db_path: Path) -> dict:
    db_path.parent.mkdir(parents=True, exist_ok=True)
    if db_path.exists():
        db_path.unlink()
    conn = db.connect(db_path)
    db.migrate(conn)
    counts = {
        "merchants": import_merchants(conn, records_dir / "merchants.json"),
        "ledger_entries": import_ledger(conn, records_dir / "ledger.db"),
        "processor_txns": import_processor(conn, records_dir / "processor_transactions.csv"),
        "bank_deposits": import_bank(conn, records_dir / "bank_feed.csv"),
    }
    conn.close()
    return counts


def main(argv=None) -> int:
    p = argparse.ArgumentParser(prog="recon")
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("build")
    sub.add_parser("report")
    q = sub.add_parser("sql")
    q.add_argument("file")
    args = p.parse_args(argv)

    if args.cmd == "build":
        for k, v in build(config.RECORDS_DIR, config.DB_PATH).items():
            print("%-16s %d" % (k, v))
        return 0
    conn = db.connect(config.DB_PATH)
    if args.cmd == "report":
        print(reconciliation_report(conn))
    else:
        for row in conn.execute(Path(args.file).read_text()).fetchall():
            print("|".join(str(v) for v in tuple(row)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
