"""Paths and constants. Override the records folder with PA_RECORDS_DIR."""
from __future__ import annotations

import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RECORDS_DIR = Path(os.environ.get("PA_RECORDS_DIR", ROOT / "records"))

MEMBERS_FILE = "members.csv"
PROVIDERS_FILE = "providers.json"
REQUESTS_FILE = "requests.csv"
POLICY_FILE = "policy_rules.json"
PAST_DECISIONS_FILE = "past_decisions.csv"

# Decisions the desk can produce.
APPROVED = "approved"
DENIED = "denied"
PENDED = "pended"
