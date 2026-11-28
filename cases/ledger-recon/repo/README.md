# Larkspur Recon: ledger reconciliation tooling

Internal tooling for Larkspur Payments, a payment facilitator for small merchants. Our ledger records every payment, refund, fee and payout. The payment processor sends us a transaction export, and our bank sends a statement feed. Finance reconciles the three at month end.

Python 3.9+ and SQLite, standard library only. SQL lives in `migrations/` and `queries/`.

## Run

```bash
python3 -m recon.cli build            # builds work/recon.db from records/ (rebuilds from scratch)
python3 -m recon.cli report           # reconciliation report
python3 -m recon.cli sql queries/daily_balance.sql    # run any .sql file against work/recon.db
```

`work/` is where the tool writes. `records/` is read only.

## Test

```bash
python3 -m unittest -q       # standard library
python3 -m pytest -q         # also works if pytest is installed
```

## Layout

| Path | What |
|---|---|
| `migrations/` | Numbered SQL files, applied once each by `recon/db.py`. Add new schema as the next number |
| `queries/` | Named SQL queries. `unmatched_ledger.sql` is the existing reconciliation check |
| `recon/importers/` | One importer per source file |
| `recon/matching.py` | Runs the named queries |
| `recon/report.py` | The text report. Copy this pattern for new reports |
| `recon/cli.py` | Command line entry point |
| `tests/` | unittest tests, using in-memory SQLite with the real migrations |
| `records/` | Extracts from production systems (synthetic copy). Read only: do not edit |

## Records (`records/`)

| File | Contents |
|---|---|
| `ledger.db` | SQLite export of the ledger, table `ledger_entries` |
| `processor_transactions.csv` | Processor export: sales and refunds, with the settlement each belongs to |
| `bank_feed.csv` | Bank statement feed: deposits and debits |
| `merchants.json` | Merchant directory |

Period: January to March 2026. Merchants are paid out daily in batches ("settlements"). The processor's cutoff is 17:00 US Eastern.
