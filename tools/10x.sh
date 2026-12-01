#!/usr/bin/env bash
# Copy the live-build commands into a project directory.
# Does not change ~/.claude. Setup does not run this script.
# Does not write settings.json.
# Usage: bash tools/10x.sh /path/to/project [--force]
set -euo pipefail

src="$(cd "$(dirname "$0")/../templates/live-build" && pwd)"
force=0
dest=""

for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    -h|--help)
      echo "Usage: bash tools/10x.sh /path/to/project [--force]"
      exit 0
      ;;
    *)
      if [ -n "$dest" ]; then
        echo "unexpected argument: $arg" >&2
        exit 2
      fi
      dest="$arg"
      ;;
  esac
done

if [ -z "$dest" ]; then
  echo "Usage: bash tools/10x.sh /path/to/project [--force]" >&2
  exit 2
fi

if [ ! -d "$dest" ]; then
  echo "project directory not found: $dest" >&2
  exit 1
fi

dest="$(cd "$dest" && pwd)"

install_file() {
  local from="$1" to="$2"
  mkdir -p "$(dirname "$to")"
  if [ -e "$to" ] && [ "$force" -ne 1 ]; then
    echo "skipped    $to (already exists)"
    return
  fi
  if [ -e "$to" ]; then
    cp "$to" "$to.bak.$(date +%s)"
    echo "backed up  $to"
  fi
  cp "$from" "$to"
  echo "installed  $to"
}

install_claude() {
  local dest_file="$dest/CLAUDE.md"
  if [ ! -e "$dest_file" ]; then
    cp "$src/CLAUDE.md" "$dest_file"
    echo "installed  $dest_file"
    return
  fi
  if grep -F -q '## How to answer me' "$dest_file"; then
    echo "CLAUDE.md already has the block: skipped"
    return
  fi
  if [ -s "$dest_file" ]; then
    local last
    last="$(tail -c 1 "$dest_file" || true)"
    if [ -n "$last" ]; then
      printf '\n' >> "$dest_file"
    fi
  fi
  printf '\n' >> "$dest_file"
  awk '
    /^## How to answer me$/ { keep=1 }
    keep {
      if (/^## / && $0 != "## How to answer me") exit
      print
    }
  ' "$src/CLAUDE.md" >> "$dest_file"
  echo "CLAUDE.md existed: appended How to answer me block"
}

for cmd in "$src"/.claude/commands/*.md; do
  install_file "$cmd" "$dest/.claude/commands/$(basename "$cmd")"
done
install_claude
mkdir -p "$dest/.snapshots"

echo
echo "Wrote the live-build template into $dest."
echo "Restart Claude Code so / lists /10x-blockers, /10x-req, /10x-build, /10x-rebuild, and /10x-demo."
echo "Then run /10x-req with the interview prompt. It creates owner-requirements.md."
echo "Setup was not run, and ~/.claude was not changed."
