---
name: inspect-records
description: Use when exploring extracted records or data files in an unfamiliar project (CSV, JSON, JSONL, SQLite, Parquet, logs) to learn their shape, quality, and sensitive fields before building on them.
---
# Inspect records

Goal: in about 5 minutes, know what the data looks like and what could go wrong when code uses it. Read-only: never modify, move, or delete the records.

1. Find them: `fd -t f -e csv -e json -e jsonl -e db -e sqlite -e parquet -e log` plus any data/, records/, fixtures/ or exports/ folders. Note counts and sizes (`du -sh`).
2. Shape, per format:
   - CSV: `mlr --icsv --opprint head -n 5`, `mlr --icsv --opprint summary` for types, nulls, distinct counts.
   - JSON/JSONL: `jq -c 'keys' | sort | uniq -c` on a sample to see field sets; `jq '.[0]'` or `head -n 3`.
   - SQLite: `sqlite3 file .tables`, `.schema`, `SELECT COUNT(*)` per table.
   - Parquet or large CSV/JSON: `duckdb -c "DESCRIBE SELECT * FROM 'file'"` and `SUMMARIZE`.
3. Quality: missing or inconsistent fields, mixed types, duplicate IDs, odd date formats, encoding issues, outliers. Give one concrete example of each problem found.
4. Links: how records relate to each other and to the code's data model (shared IDs, foreign keys). Cite the file paths in the code that read them.
5. Sensitive data: flag personal, health, or financial fields. Never print full values of those fields; show only field names and counts.

If tools are missing (fd, mlr, jq, or duckdb are not guaranteed on the VM; on Debian and Ubuntu fd may be `fdfind`), use these. Try an install once only if you are allowed; otherwise go straight to the fallbacks:
- Find: `find . -type f \( -name '*.csv' -o -name '*.json' -o -name '*.jsonl' -o -name '*.db' -o -name '*.sqlite' -o -name '*.parquet' -o -name '*.log' \)` plus `du -sh`.
- Shape and size: `head -5 FILE` and `wc -l FILE`.
- CSV profile: a short `python3` script with the `csv` module that prints the header, row count, distinct counts per column, blanks per column, and duplicate keys per key column and per date column. Print counts and field names only for sensitive columns.
- JSON: `python3 -m json.tool FILE | head -40`. For JSONL, `head -n 3 FILE` and a python3 loop that counts the key sets.
- SQLite without the sqlite3 CLI: `python3 -c` with the `sqlite3` module to list tables and run `SELECT COUNT(*)`.

Report under 300 words: what exists, the schema per source, quality issues with examples, how it maps to the code, sensitive fields, and what this means for the requested change. Add the key points to NOTES.md.
