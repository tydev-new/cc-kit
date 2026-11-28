#!/usr/bin/env bash
# Installs the interview kit into ~/.claude (or $CLAUDE_CONFIG_DIR).
# Any existing file that would change is backed up first as <file>.bak.<timestamp>.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$dest/agents" "$dest/commands" "$dest/skills"

install_file() {
  local from="$1" to="$2"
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

install_file "$src/CLAUDE.md" "$dest/CLAUDE.md"
for dir in agents commands; do
  for f in "$src/$dir"/*.md; do
    install_file "$f" "$dest/$dir/$(basename "$f")"
  done
done
for d in "$src"/skills/*/; do
  [ -f "$d/SKILL.md" ] || continue
  name="$(basename "$d")"
  mkdir -p "$dest/skills/$name"
  install_file "$d/SKILL.md" "$dest/skills/$name/SKILL.md"
done

# Off-VM guard: merge the deny rules in settings.json into the user's settings.json.
# Needs python3. The rule syntax (Bash(cmd:*)) is an assumption: check it on the VM's Claude Code version.
if command -v python3 >/dev/null 2>&1; then
  target="$dest/settings.json"
  python3 - "$src/settings.json" "$target" <<'PY'
import json, os, sys
src, dst = sys.argv[1], sys.argv[2]
new = json.load(open(src))
cur = json.load(open(dst)) if os.path.exists(dst) else {}
deny = cur.setdefault("permissions", {}).setdefault("deny", [])
added = [r for r in new["permissions"]["deny"] if r not in deny]
deny.extend(added)
if added:
    if os.path.exists(dst):
        import shutil, time
        shutil.copy(dst, "%s.bak.%d" % (dst, int(time.time())))
    with open(dst, "w") as f:
        json.dump(cur, f, indent=2)
        f.write("\n")
print("settings    %s (added %d deny rules)" % (dst, len(added)))
PY
else
  echo "python3 not found: skipped the deny rules. Add the ones in $src/settings.json to $dest/settings.json by hand."
fi

echo "Done. Start claude (or restart it), run /memory to confirm CLAUDE.md loaded, ask 'what subagents and skills do you have?' (expect codebase-mapper, qa-tester and inspect-records), then type / to see /explain and /question."
