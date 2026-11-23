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

Report under 300 words: what exists, the schema per source, quality issues with examples, how it maps to the code, sensitive fields, and what this means for the requested change. Add the key points to NOTES.md.
