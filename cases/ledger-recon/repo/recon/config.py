"""Paths. Records are read only. Everything the tool writes goes under work/."""
from __future__ import annotations

import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RECORDS_DIR = Path(os.environ.get("RECON_RECORDS_DIR", ROOT / "records"))
WORK_DIR = Path(os.environ.get("RECON_WORK_DIR", ROOT / "work"))
DB_PATH = WORK_DIR / "recon.db"
MIGRATIONS_DIR = ROOT / "migrations"
QUERIES_DIR = ROOT / "queries"
