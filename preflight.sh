#!/usr/bin/env bash
# 60-second VM preflight. Read-only: installs nothing and changes nothing.
# Run it from the repo root: bash ~/cc-kit/preflight.sh
echo "== tools"
for t in claude git python3 rg fd fdfind mlr duckdb jq sqlite3 tmux vim vi nano less; do
  if command -v "$t" >/dev/null 2>&1; then printf '  %-8s ok\n' "$t"; else printf '  %-8s MISSING\n' "$t"; fi
done
echo "== versions"
claude --version 2>&1 | head -1
python3 --version 2>&1
git --version 2>&1
if sudo -n true 2>/dev/null; then echo "  sudo: yes"; else echo "  sudo: no (plan on fallbacks)"; fi
if python3 -c "import pytest" 2>/dev/null; then echo "  pytest: installed"; else echo "  pytest: not installed"; fi
echo "== repo"
git status -sb 2>&1 | head -5
echo "  starting commit: $(git rev-parse --short HEAD 2>&1)"
git log --oneline -3 2>&1
ls -1 | head -20
ls pyproject.toml setup.cfg pytest.ini tox.ini Makefile package.json requirements*.txt 2>/dev/null
ls -d tests test records 2>/dev/null
echo "== terminal"
echo "  cols: $(tput cols 2>/dev/null)  TERM: ${TERM:-unset}  TMUX: ${TMUX:+inside tmux}"
