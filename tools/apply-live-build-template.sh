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
install_file "$src/requirements.md" "$dest/requirements.md"

mkdir -p "$dest/out" "$dest/.snapshots"
if [ ! -e "$dest/out/README.md" ]; then
  cp "$src/out/README.md" "$dest/out/README.md"
  echo "installed  $dest/out/README.md"
else
  echo "skipped    $dest/out/README.md (already exists)"
fi

echo
echo "Wrote the live-build template into $dest."
echo "Paste the opening prompt under Task in requirements.md."
echo "Setup was not run, and ~/.claude was not changed."
