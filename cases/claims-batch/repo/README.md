# Harbor Mutual claims desk tools

Internal tools for Harbor Mutual's auto claims desk. The nightly adjudication job still runs in COBOL on the mainframe. This repository holds that job, the copybooks, a short policy note, a recent extract of the master files, and a Python port the desk uses during the day.

Python 3.9 or later, standard library only. Tests use unittest. The COBOL sources are here to read. They are not compiled in this repository.

## Run

```
python3 -m harbor report                 # summary of the claims extract
python3 -m harbor adjudicate CLM00001    # re-run the ported rules on one claim
```

## Test

```
python3 -m unittest discover -s tests -v
```

## Layout

| Path | What |
|---|---|
| `cobol/ADJCLM.CBL` | Nightly adjudication program |
| `cobol/CLMREC.CPY`, `cobol/POLREC.CPY` | Copybooks for the claim and policy records |
| `cobol/ADJCLM.JCL` | JCL that runs the nightly job |
| `docs/claims-policy.md` | Operating policy the job is supposed to follow |
| `harbor/` | Daytime Python port: load the extract, print a summary, re-run a subset of the rules |
| `tests/` | unittest tests. Small fixtures live in `tests/fixtures/` |
| `records/` | CSV extract of the mainframe files. Read only. Do not edit |

## Records (`records/`)

| File | Contents |
|---|---|
| `policies.csv` | Policy master: term, status, deductible, and coverages |
| `claims.csv` | Recent claims, with the decision posted by the nightly job and any later appeal outcome |

Snapshot date: 2026-05-31. Do not edit these files.
