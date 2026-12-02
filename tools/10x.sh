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
  if [ -e "$to" ]; then
    if [ "$force" -ne 1 ] && cmp -s "$from" "$to"; then
      echo "unchanged  $to"
      return
    fi
    cp "$to" "$to.bak.$(date +%s).$$.$RANDOM"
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
  if ! command -v python3 >/dev/null 2>&1; then
    echo "python3 is required to update an existing CLAUDE.md" >&2
    exit 1
  fi
  python3 - "$src/CLAUDE.md" "$dest_file" <<'CLAUDEPY'
import sys
from pathlib import Path

src, dest = Path(sys.argv[1]), Path(sys.argv[2])
src_text = src.read_text()
dest_text = dest.read_text()

HEADINGS = [
    "## Files",
    "## Current target",
    "## The summary trail",
    "## The Slice board",
    "## While building",
    "## Agent files",
    "## Records and secrets",
    "## Verifying",
]
NEW_MARKER = "2 to 3 lines"

def section_for(text, heading):
    lines = text.splitlines(keepends=True)
    buf = []
    keep = False
    for line in lines:
        raw = line.rstrip("\n")
        if raw == heading:
            keep = True
            buf = [line]
            continue
        if keep:
            if line.startswith("## "):
                break
            buf.append(line)
    return ("".join(buf).rstrip() + "\n") if buf else ""

def has_heading(text, heading):
    return any(line.rstrip("\n") == heading for line in text.splitlines())

def replace_section(text, heading, new_section):
    lines = text.splitlines(keepends=True)
    out = []
    i = 0
    found = False
    while i < len(lines):
        if lines[i].rstrip("\n") == heading:
            out.append(new_section if new_section.endswith("\n") else new_section + "\n")
            i += 1
            while i < len(lines) and not lines[i].startswith("## "):
                i += 1
            found = True
            continue
        out.append(lines[i])
        i += 1
    return "".join(out), found

def subsection_for(text, heading):
    lines = text.splitlines(keepends=True)
    buf = []
    keep = False
    for line in lines:
        raw = line.rstrip("\n")
        if raw == heading:
            keep = True
            buf = [line]
            continue
        if keep:
            if line.startswith("## ") or line.startswith("### "):
                break
            buf.append(line)
    return ("".join(buf).rstrip() + "\n") if buf else ""

updated_answer = False
if has_heading(dest_text, "## How to answer me") and NEW_MARKER not in dest_text:
    chat = subsection_for(src_text, "### Chat reply")
    if not chat:
        raise SystemExit("template missing Chat reply")
    body = chat.split("\n", 1)[1] if "\n" in chat else ""
    new_ans = "## How to answer me\n" + (body if body.startswith("\n") else "\n" + body)
    dest_text, ok = replace_section(dest_text, "## How to answer me", new_ans)
    if not ok:
        raise SystemExit("failed to update How to answer me")
    updated_answer = True

appended = []
out = dest_text
if out and not out.endswith("\n"):
    out += "\n"
for heading in HEADINGS:
    if has_heading(out, heading):
        continue
    block = section_for(src_text, heading)
    if not block:
        raise SystemExit("template missing section: " + heading)
    if out and not out.endswith("\n\n"):
        out += "\n"
    out += block
    if not out.endswith("\n"):
        out += "\n"
    appended.append(heading[3:])

if updated_answer or appended:
    dest.write_text(out)
    parts = []
    if appended:
        parts.append("appended missing kit sections")
    if updated_answer:
        parts.append("updated How to answer me")
    print("CLAUDE.md existed: " + "; ".join(parts))
else:
    print("CLAUDE.md already has the kit sections: skipped")
CLAUDEPY
}

for cmd in "$src"/.claude/commands/*.md; do
  install_file "$cmd" "$dest/.claude/commands/$(basename "$cmd")"
done
install_claude
mkdir -p "$dest/.snapshots"

echo
echo "Wrote the live-build template into $dest."
echo "Restart Claude Code so / lists /10x-req, /10x-build, and /10x-reset."
echo "Then run /10x-req with the interview prompt. It creates owner-requirements.md."
echo "Setup was not run, and ~/.claude was not changed."
