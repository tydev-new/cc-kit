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
  design-alts
  design-decide
  design-plan
  build-slice
  explain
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
echo "Records lock, after Explore names the path: bash $src/lock-records.sh path/to/records"
