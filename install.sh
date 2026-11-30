#!/usr/bin/env bash
# Installs the interview skills into ~/.claude (or $CLAUDE_CONFIG_DIR).
# Does not install agents or commands. Does not write or edit any CLAUDE.md.
# Does not copy the interview runbook or start a timer. Does not start Claude.
# Any existing file that would change is backed up first as <file>.bak.<timestamp>.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$dest/skills"

skills=(
  explore-overview
  explore-slice
  design-plan
  build-slice
  explain
)

# Previous kits installed these. A re-run removes them so / does not list retired commands.
retired_skills=(
  design-alts
  design-decide
  inspect-records
)

install_file() {
  local from="$1" to="$2"
  mkdir -p "$(dirname "$to")"
  if [ -e "$to" ]; then
    if cmp -s "$from" "$to"; then
      echo "unchanged  $to"
      return
    fi
    cp "$to" "$to.bak.$(date +%s)"
    echo "backed up  $to"
  fi
  cp "$from" "$to"
  echo "installed  $to"
}

# commands/explain.md would register another /explain and clash with skills/explain.
if [ -e "$dest/commands/explain.md" ]; then
  bak="$dest/commands/explain.md.bak.$(date +%s)"
  mv "$dest/commands/explain.md" "$bak"
  echo "moved aside $dest/commands/explain.md -> $bak"
  echo "           (old command conflicts with ~/.claude/skills/explain/SKILL.md)"
fi

for name in "${skills[@]}"; do
  from="$src/skills/$name/SKILL.md"
  if [ ! -f "$from" ]; then
    echo "missing skill: $from" >&2
    exit 1
  fi
  install_file "$from" "$dest/skills/$name/SKILL.md"
done

for name in "${retired_skills[@]}"; do
  if [ -e "$dest/skills/$name" ]; then
    rm -rf "$dest/skills/$name"
    echo "removed    $dest/skills/$name"
  fi
done

# Old paste installs dropped this next to the Claude config. The runbook uses chmod directly.
if [ -e "$dest/lock-records.sh" ]; then
  rm -f "$dest/lock-records.sh"
  echo "removed    $dest/lock-records.sh"
fi

# A kit must not leave its own CLAUDE.md or cc-kit.md in the Claude config.
# Leave a user or project CLAUDE.md alone.
if [ -e "$dest/cc-kit.md" ]; then
  rm -f "$dest/cc-kit.md"
  echo "removed    $dest/cc-kit.md"
fi

# These agents and commands are not part of the kit. Drop them if an older copy left them.
for leftover in \
  "$dest/agents/codebase-mapper.md" \
  "$dest/agents/qa-tester.md" \
  "$dest/commands/question.md"
do
  if [ -e "$leftover" ]; then
    rm -f "$leftover"
    echo "removed    $leftover"
  fi
done

# Off-VM deny rules only. Existing rules are kept. Records paths are not hard-coded here.
if command -v python3 >/dev/null 2>&1; then
  target="$dest/settings.json"
  python3 - "$src/settings.json" "$target" <<'PY'
import json, os, shutil, sys, time
src, dst = sys.argv[1], sys.argv[2]
new = json.load(open(src))
cur = json.load(open(dst)) if os.path.exists(dst) else {}
deny = cur.setdefault("permissions", {}).setdefault("deny", [])
added = [r for r in new["permissions"]["deny"] if r not in deny]
deny.extend(added)
if added:
    if os.path.exists(dst):
        shutil.copy(dst, "%s.bak.%d" % (dst, int(time.time())))
    with open(dst, "w") as f:
        json.dump(cur, f, indent=2)
        f.write("\n")
print("settings    %s (added %d deny rules)" % (dst, len(added)))
PY
else
  echo "python3 not found: skipped the deny rules. Add the ones in $src/settings.json to $dest/settings.json by hand."
fi

echo
echo "Installed skills under $dest/skills/. Did not install agents or commands."
echo "Did not modify CLAUDE.md, did not copy the runbook, and did not start a timer or Claude."
echo "Suggested tmux session (run it yourself; it does not open the runbook):"
echo "  tmux new-session -s interview \\; split-window -h"
