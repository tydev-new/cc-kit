#!/usr/bin/env bash
# Copy the live-build commands into a project directory.
# Does not change ~/.claude. Writes or merges project .claude/settings.json so the check script can run without a permission prompt.
# From the project folder (macOS):
#   curl -fsSL https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- .
# From the project folder (Linux):
#   wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- .
# From a checkout: bash setup.sh /path/to/project [--force]
set -euo pipefail

usage() {
  echo "Usage: bash setup.sh /path/to/project [--force]"
  echo "From the project folder you can also pipe the script:"
  echo "  curl -fsSL https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- ."
  echo "  wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash -s -- ."
}

force=0
dest=""
kit=""
src=""
cleanup_kit=""

cleanup() {
  if [[ -n "$cleanup_kit" && -d "$cleanup_kit" ]]; then
    rm -rf "$cleanup_kit"
  fi
}
trap cleanup EXIT

kit_complete() {
  local root="$1"
  [[ -f "$root/10x/CLAUDE.md" \
     && -f "$root/10x/schema.md" \
     && -f "$root/10x/check-files.sh" \
     && -f "$root/10x/commands/10x-req.md" \
     && -f "$root/10x/commands/10x-build.md" \
     && -f "$root/10x/commands/10x-reset.md" ]]
}

find_kit_root() {
  local base="$1"
  local found
  found="$(find "$base" -path '*/10x/commands/10x-req.md' 2>/dev/null | head -n 1 || true)"
  if [[ -n "$found" ]]; then
    (cd "$(dirname "$found")/../.." && pwd)
  fi
}

download_kit() {
  cleanup_kit="$(mktemp -d "${TMPDIR:-/tmp}/cc-kit-setup.XXXXXX")"
  local archive="$cleanup_kit/kit.tar.gz"
  local source="${CC_KIT_TARBALL:-https://github.com/tydev-new/cc-kit/archive/refs/heads/main.tar.gz}"
  echo "Kit files not found next to setup.sh. Downloading the kit archive..."
  if [[ -f "$source" ]]; then
    cp "$source" "$archive"
  elif command -v curl >/dev/null 2>&1; then
    curl -fsSL "$source" -o "$archive"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$archive" "$source"
  else
    echo "Need curl or wget to download the kit, or set CC_KIT_TARBALL to a local archive." >&2
    exit 1
  fi
  tar -xzf "$archive" -C "$cleanup_kit"
  kit="$(find_kit_root "$cleanup_kit")"
  if [[ -z "$kit" ]] || ! kit_complete "$kit"; then
    echo "The downloaded archive did not contain the live-build kit files." >&2
    exit 1
  fi
}

resolve_kit() {
  local candidate=""
  if [[ -n "${BASH_SOURCE[0]:-}" && "${BASH_SOURCE[0]}" != "-" && "${BASH_SOURCE[0]}" != "environment" ]]; then
    if candidate="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"; then
      if kit_complete "$candidate"; then
        kit="$candidate"
        return
      fi
    fi
  fi
  download_kit
}

for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    -h|--help)
      usage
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
  usage >&2
  exit 2
fi

if [ ! -d "$dest" ]; then
  echo "project directory not found: $dest" >&2
  exit 1
fi

dest="$(cd "$dest" && pwd)"
resolve_kit
src="$kit/10x"

if [ "$dest" = "$kit" ] || { [ -f "$dest/setup.sh" ] && kit_complete "$dest"; }; then
  echo "Choose a project directory outside the cc-kit checkout." >&2
  exit 1
fi
if ! kit_complete "$kit"; then
  echo "Missing kit files. Run setup.sh from a complete cc-kit checkout, or pipe it so it can download the archive." >&2
  exit 1
fi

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

# Allow the installed check script to run without a Claude Code permission prompt.
# Rules use the current Bash permission syntax: a trailing :* is the same as a trailing space and *.
KIT_CHECK_ALLOW='Bash(.claude/10x-check.sh:*)
Bash(bash .claude/10x-check.sh:*)'

install_settings() {
  local to="$dest/.claude/settings.json"
  local tmp status rc
  mkdir -p "$(dirname "$to")"
  tmp="$(mktemp)"

  merge_settings_python() {
    python3 - "$to" "$tmp" "$KIT_CHECK_ALLOW" <<'PY'
import json, sys
from pathlib import Path

src = Path(sys.argv[1])
out = Path(sys.argv[2])
wanted = [line for line in sys.argv[3].splitlines() if line.strip()]

def dump(data):
    out.write_text(json.dumps(data, indent=2) + "\n")

existing = None
if src.exists():
    raw = src.read_text()
    if raw.strip():
        try:
            existing = json.loads(raw)
        except json.JSONDecodeError:
            print("error")
            sys.exit(2)
    else:
        existing = {}

if existing is None:
    dump({"permissions": {"allow": list(wanted)}})
    print("installed")
    sys.exit(0)

if not isinstance(existing, dict):
    print("error")
    sys.exit(2)

perms = existing.get("permissions")
if perms is None:
    existing["permissions"] = {"allow": list(wanted)}
    dump(existing)
    print("updated")
    sys.exit(0)
if not isinstance(perms, dict):
    print("error")
    sys.exit(2)

allow = perms.get("allow")
if allow is None:
    perms["allow"] = list(wanted)
    dump(existing)
    print("updated")
    sys.exit(0)
if not isinstance(allow, list):
    print("error")
    sys.exit(2)

missing = [rule for rule in wanted if rule not in allow]
if not missing:
    print("unchanged")
    sys.exit(0)
perms["allow"] = list(allow) + missing
dump(existing)
print("updated")
PY
  }

  merge_settings_jq() {
    local wanted_json
    wanted_json="$(printf '%s\n' "$KIT_CHECK_ALLOW" | jq -R . | jq -s .)"
    if [ ! -e "$to" ] || [ ! -s "$to" ]; then
      jq -n --argjson wanted "$wanted_json" '{permissions: {allow: $wanted}}' > "$tmp"
      echo "installed"
      return 0
    fi
    if ! jq -e . "$to" >/dev/null 2>&1; then
      echo "error"
      return 2
    fi
    if ! jq -e --argjson wanted "$wanted_json" '
      (.permissions? == null or (.permissions | type == "object"))
      and (.permissions.allow? == null or (.permissions.allow | type == "array"))
    ' "$to" >/dev/null; then
      echo "error"
      return 2
    fi
    if jq -e --argjson wanted "$wanted_json" '
      .permissions.allow as $a | $a != null and all($wanted[]; . as $r | $a | index($r))
    ' "$to" >/dev/null; then
      echo "unchanged"
      return 0
    fi
    jq --argjson wanted "$wanted_json" '
      .permissions = (.permissions // {})
      | .permissions.allow = (
          (.permissions.allow // []) +
          [$wanted[] | select(. as $r | ((.permissions.allow // []) | index($r)) | not)]
        )
    ' "$to" > "$tmp"
    echo "updated"
  }

  write_fresh_settings() {
    cat > "$tmp" <<'JSON'
{
  "permissions": {
    "allow": [
      "Bash(.claude/10x-check.sh:*)",
      "Bash(bash .claude/10x-check.sh:*)"
    ]
  }
}
JSON
  }

  rc=0
  if command -v python3 >/dev/null 2>&1; then
    set +e
    status="$(merge_settings_python)"
    rc=$?
    set -e
  elif command -v jq >/dev/null 2>&1; then
    set +e
    status="$(merge_settings_jq)"
    rc=$?
    set -e
  else
    if [ ! -e "$to" ]; then
      write_fresh_settings
      mv "$tmp" "$to"
      echo "installed  $to"
      return 0
    fi
    rm -f "$tmp"
    echo "Could not merge kit permission rules into $to (need python3 or jq); existing settings were left unchanged."
    return 0
  fi

  if [ "$status" = "unchanged" ]; then
    rm -f "$tmp"
    echo "unchanged  $to"
    return 0
  fi
  if [ "$status" != "installed" ] && [ "$status" != "updated" ]; then
    rm -f "$tmp"
    echo "Could not merge kit permission rules into $to; existing settings were left unchanged."
    return 0
  fi
  if [ "$status" = "updated" ] && [ -e "$to" ]; then
    cp "$to" "$to.bak.$(date +%s).$$.$RANDOM"
    echo "backed up  $to"
  fi
  mv "$tmp" "$to"
  echo "$status  $to"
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
from hashlib import sha256
from pathlib import Path

src, dest = Path(sys.argv[1]), Path(sys.argv[2])
src_text = src.read_text()
dest_text = dest.read_text()

HEADINGS = [
    "## Files",
    "## Current target",
    "## While building",
    "## Records and secrets",
    "## Verifying",
    "## Readability and chat",
]
REMOVED_HEADINGS = [
    "## The summary trail",
    "## The Slice board",
    "## Agent files",
]
PREVIOUS_KIT_CLAUDE_SHA256 = {
    "1c42a5a98e74b00363ce75c911b5dfa13865410c8f5a9e11624f51b9729886d3",
    "0b07a2450db7ebaa7da790e806a0128b9e9eab4f39097458ca737d81266c97d7",
}
LEGACY_SECTION_SHA256 = {
    '## Current target': {'3fbbe3158182e7e35883abd4222a21e99bbeae2103343f439dfb444718e2c60f', 'bec1fea2f523b158e516538808a2e1ed159d9b05f614b9250c9dc276c83b7525'},
    '## Files': {'8940b436cac3d1f4d4aafb1dc99b997341c6811032b4ed62a9e8cd4d6896df2b', '3cdbadc86dd9950b5b1f173feb8d695edc4a3b3a45d4b60d9c72dfbb366d0be6', '003dba230b554cec4384c4df9d7ab769341eb8e158fbdaee76ff31aad550c278', '320766c741d31d1b8db3611338b0e92b19676bed41c5bbd687f8be89d97ba161'},
    '## The summary trail': {'12dd9cf07a6731e08367a79fb35dec6ea352b8feb85b043cedf7d60c372a7c4d', '88432dc3b57b1d10105c6d385c8fe8a9944dab2992f838adb6713e901aef0069', '50ae40dde2ad5d7714486185f065cfe9614a6b41fcf108088dd369fa87c606bc', 'b6568993aa9b0b9f36945622d89ea1b16ed11350427bed64b9b8249a23065815', 'd6be9f5b5d03653333611c47fe35536577e4595d843e3fff96ae47376b53752d'},
    '## The Slice board': {'8fb376d13cda0c6a1635f323165f6c776b9a868eab3ff40e30ec899e2181be12', '8ce1a9699a24f14de215f98ef3ed38cd2e303c3922f9eb0060a9962553f9f1b5', '54b20879163598ecfe8b53338a243fc32e43ce9ed8bbf7476172ee04e0f2c93f', '5c067ddbd3e89aeb0e9059383a5d66cdec02fe93146b924bf5d5f2f2ed662ee3', '0d8139d5b3e36dff0650f40d470a92094681293c28a0657848a7518b98ce50b3', 'ac1bfbcab3f6578ba586015deac92904ec2c3cfe72ef05ff87d81867427a0cb9', '3712a466f9149abae2f17b34ef714ec77d745e95639236298c9f44918c265ca7'},
    '## While building': {'f4c1f0bbd74dc60d40e8068d81cf37087e03ee9ba178dbc07c5d04c2f2612113'},
    '## Agent files': {'d1ad0cc55a51140e8380a87bb49e2948a1af28df1c6bfb9aecac9d010bf175e3', '579c0612d18650ddd2e64c9c5f7812c3241acc1644eed85d68bb8f7d3d9d975c', '525bd24354d2fd36b2795cdc71acf116bd28f2d458056ac81c4bcd0538dcc9f5'},
    '## Records and secrets': {'a90535804c9db3f8279fa26eeb97e9c2d390b70f4e990af78acfc4b752a119fd', '527965c7e45e2ae811d0e000523c9e52e509bc0a04def059b3e49431f9c19a9b'},
}
LEGACY_CHAT_SHA256 = {"b8f342eb3042c47cd352f25cb29780c8b35cc44ad9c476db35def699ff9d3dce", "2bac5b6b41929c818371b819cfd0d756c2e910935fe50b80df268ad0d7010e4a", '8bc21007331924e892baef07bda2883dff00cf057108a871414502f151403e85'}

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
            out.append(new_section.rstrip() + "\n\n")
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

def delete_section(text, heading):
    lines = text.splitlines(keepends=True)
    out = []
    i = 0
    found = False
    while i < len(lines):
        if lines[i].rstrip("\n") == heading:
            i += 1
            while i < len(lines) and not lines[i].startswith("## "):
                i += 1
            found = True
            continue
        out.append(lines[i])
        i += 1
    return "".join(out), found

if sha256(dest_text.encode()).hexdigest() in PREVIOUS_KIT_CLAUDE_SHA256 or sha256(dest_text.rstrip().encode()).hexdigest() in PREVIOUS_KIT_CLAUDE_SHA256:
    dest.write_text(src_text)
    print("CLAUDE.md existed: upgraded unchanged sections from the previous kit")
    raise SystemExit(0)

updated_answer = False
answer = section_for(dest_text, "## How to answer me")
if answer and sha256(answer.rstrip().encode()).hexdigest() in LEGACY_CHAT_SHA256:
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
upgraded = []
preserved = []
for heading, digests in LEGACY_SECTION_SHA256.items():
    current = section_for(out, heading)
    desired = section_for(src_text, heading)
    if heading in REMOVED_HEADINGS:
        if current and sha256(current.rstrip().encode()).hexdigest() in digests:
            out, _ = delete_section(out, heading)
            upgraded.append(heading[3:])
        elif current:
            preserved.append(heading[3:])
        continue
    if current and desired and sha256(current.rstrip().encode()).hexdigest() in digests:
        out, _ = replace_section(out, heading, desired)
        upgraded.append(heading[3:])
    elif current and desired and current != desired:
        preserved.append(heading[3:])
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

if updated_answer or appended or upgraded:
    dest.write_text(out)
    parts = []
    if appended:
        parts.append("appended missing kit sections")
    if upgraded:
        parts.append("upgraded unchanged sections from the previous kit")
    if updated_answer:
        parts.append("updated How to answer me")
    print("CLAUDE.md existed: " + "; ".join(parts))
else:
    print("CLAUDE.md already has the kit sections: skipped")
if preserved:
    print("Preserved existing non-template sections; review for old live-build wording: " + ", ".join(preserved))
CLAUDEPY
}

for cmd in "$src"/commands/*.md; do
  install_file "$cmd" "$dest/.claude/commands/$(basename "$cmd")"
done
install_file "$src/schema.md" "$dest/.claude/10x-schema.md"
install_file "$src/check-files.sh" "$dest/.claude/10x-check.sh"
chmod +x "$dest/.claude/10x-check.sh"
install_settings
install_claude
mkdir -p "$dest/.snapshots"

retired_stamp="$(date +%s)"
retired_dir=""
for name in 10x-blockers.md 10x-demo.md 10x-rebuild.md 10x-intro.md; do
  retired_src="$dest/.claude/commands/$name"
  if [ -f "$retired_src" ]; then
    if [ -z "$retired_dir" ]; then
      retired_dir="$dest/.snapshots/retired-commands-$retired_stamp"
      mkdir -p "$retired_dir"
    fi
    mv "$retired_src" "$retired_dir/$name"
    echo "moved retired command  $retired_src to $retired_dir/$name"
  fi
done

echo
echo "Wrote the live-build template into $dest."
echo "Restart Claude Code so / lists /10x-req, /10x-build, and /10x-reset."
echo "Then run /10x-req with the interview prompt. It creates owner-requirements.md."
echo "No global Claude settings or packages were changed."
