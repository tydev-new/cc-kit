# Maintainers only

The files here generate the `records/` folders for the practice cases, with fixed seeds. They also describe the hidden data problems, so **do not read them before a practice run**: they spoil the case.

```bash
python3 cases/_maintainers/gen_prior_auth.py      # writes cases/prior-auth/repo/records/
python3 cases/_maintainers/gen_returns.py
python3 cases/_maintainers/gen_ledger_recon.py
```

Each takes an optional output directory. Running one twice gives byte-identical files. Do not copy this folder to the practice VM's project.
