#!/usr/bin/env bash
# Copy the live-build project template into a project directory.
# Does not change ~/.claude. Setup does not run this script.
# Usage: bash tools/apply-live-build-template.sh /path/to/project [--force]
set -euo pipefail

src="$(cd "$(dirname "$0")/../templates/live-build" && pwd)"
force=0
dest=""

for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    -h|--help)
      echo "Usage: bash tools/apply-live-build-template.sh /path/to/project [--force]"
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
  echo "Usage: bash tools/apply-live-build-template.sh /path/to/project [--force]" >&2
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

install_file "$src/.claude/settings.json" "$dest/.claude/settings.json"
install_file "$src/CLAUDE.md" "$dest/CLAUDE.md"
for cmd in "$src"/.claude/commands/*.md; do
  install_file "$cmd" "$dest/.claude/commands/$(basename "$cmd")"
done
mkdir -p "$dest/.snapshots"

echo
echo "Wrote the live-build template into $dest."
echo "Restart Claude Code so / lists /10x-blockers, /10x-req, /10x-build, /10x-rebuild, and /10x-demo."
echo "Then run /10x-req with the interview prompt. It creates owner-requirements.md."
echo "Setup was not run, and ~/.claude was not changed."
