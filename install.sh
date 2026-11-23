#!/usr/bin/env bash
# Installs the interview kit into ~/.claude (or $CLAUDE_CONFIG_DIR).
# Any existing file that would change is backed up first as <file>.bak.<timestamp>.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"
dest="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
mkdir -p "$dest/agents" "$dest/commands"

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

echo "Done. Start claude (or restart it), then run /memory and /agents to confirm, and type /explain to check the command is there."
