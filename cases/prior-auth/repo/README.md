# Meridian PA: prior authorization desk tooling

Internal tooling for Meridian Health Plan's utilization management team. It reads the member, provider, policy and request extracts and applies a set of rules to decide whether a prior authorization request is approved, denied, or pended for a nurse reviewer.

Python 3.9+, standard library only. Tests use pytest.

## Run

```bash
python3 -m priorauth report                      # decision summary over records/requests.csv
python3 -m priorauth decide PA-2026-000010       # one request
```

## Test

```bash
python3 -m pip install pytest    # only if pytest is missing
python3 -m pytest -q
```

## Layout

| Path | What |
|---|---|
| `priorauth/engine.py` | Runs every rule on a request, combines the results (deny beats pend beats approve) |
| `priorauth/rules/` | One file per rule. Register new rules in `rules/__init__.py` |
| `priorauth/loaders/` | CSV and JSON readers for the extracts |
| `priorauth/codes/` | ICD-10, CPT and NPI format checks |
| `priorauth/reports/summary.py` | The decision summary. Copy this pattern for new reports |
| `priorauth/cli.py` | Command line entry point |
| `tests/` | pytest tests. Small fixtures live in `tests/fixtures/` |
| `records/` | Extracts from the production systems (synthetic copy). Read only: do not edit |

## Records (`records/`)

| File | Contents |
|---|---|
| `members.csv` | Members and their coverage |
| `providers.json` | Provider directory |
| `policy_rules.json` | Which procedures need prior auth, and the plan's criteria |
| `requests.csv` | Prior auth requests received January to March 2026 |
| `past_decisions.csv` | Decisions made October to December 2025, with appeal outcomes |

The extracts come from three intake systems (`source_system` A, B and C). Snapshot date: 2026-03-31.
