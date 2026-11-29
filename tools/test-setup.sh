#!/usr/bin/env bash
# Covers vm-setup.sh, install.sh, and bootstrap-paste.sh.
# Uses a fake HOME. Does not start Claude, tmux, or a timer.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

skills=(
  explore-overview
  explore-slice
  design-plan
  build-slice
  explain
)

retired=(
  design-alts
  design-decide
  inspect-records
)

for name in "${skills[@]}"; do
  skill="$root/skills/$name/SKILL.md"
  [ -f "$skill" ] || fail "missing $skill"
  grep -q '^disable-model-invocation: true$' "$skill" || fail "$name missing disable-model-invocation"
done
for name in "${retired[@]}"; do
  [ ! -e "$root/skills/$name" ] || fail "$name is still in the kit"
done
[ -f "$root/interview-runbook.md" ] || fail "runbook missing from the repo"
grep -q '^\- \[8\]' "$root/interview-runbook.md" || fail "runbook lost the minute-8 mark"
grep -q 'chmod -R a-w' "$root/interview-runbook.md" || fail "runbook lost the chmod line"
grep -q 'chmod -R u+w' "$root/interview-runbook.md" || fail "runbook lost the undo line"
if grep -q 'lock-records' "$root/interview-runbook.md"; then
  fail "runbook still names lock-records"
fi
grep -q '2 or 3 candidate slices' "$root/skills/explore-overview/SKILL.md" || fail "explore-overview missing candidate slices"
grep -q 'feature-detail questions' "$root/skills/explore-slice/SKILL.md" || fail "explore-slice missing feature-detail questions"
grep -q 'Do not ask the interviewer yourself' "$root/skills/design-plan/SKILL.md" || fail "design-plan still asks the interviewer"
grep -q 'As soon as the first agreed check passes, commit' "$root/skills/build-slice/SKILL.md" || fail "build-slice missing the first commit"
grep -q 'git rev-parse --short HEAD' "$root/skills/explain/SKILL.md" || fail "explain missing the starting commit"
if grep -q 'design-alts' "$root/skills/design-plan/SKILL.md"; then
  fail "design-plan still names design-alts"
fi
[ ! -e "$root/CLAUDE.md" ] || fail "kit CLAUDE.md should not be shipped"
[ ! -e "$root/cc-kit.md" ] || fail "cc-kit.md should not be shipped"
[ ! -e "$root/lock-records.sh" ] || fail "lock-records.sh is still in the kit"
[ ! -e "$root/agents/codebase-mapper.md" ] || fail "codebase-mapper still in the kit"
[ ! -e "$root/agents/qa-tester.md" ] || fail "qa-tester still in the kit"
[ ! -e "$root/commands/explain.md" ] || fail "commands/explain.md still in the kit"
[ ! -e "$root/commands/question.md" ] || fail "commands/question.md still in the kit"
if grep -RIn --exclude-dir=records --exclude=test-setup.sh -E '\bOde\b|pre-read|official score|official schedule' "$root"; then
  fail "company name or an official pre-read phrase remains"
fi

# --- vm-setup: skills, no CLAUDE.md, no runbook, tmux merge, retired leftovers removed ---
home="$tmp/home"
dest="$home/.claude"
proj="$tmp/proj"
mkdir -p "$home" "$dest/commands" "$dest/agents" "$proj"
printf '# user rules\nkeep me\n' > "$dest/CLAUDE.md"
printf '# sample project\n' > "$proj/CLAUDE.md"
cp "$dest/CLAUDE.md" "$tmp/user-claude.before"
cp "$proj/CLAUDE.md" "$tmp/proj-claude.before"
printf 'old explain command\n' > "$dest/commands/explain.md"
printf 'old question command\n' > "$dest/commands/question.md"
printf 'old mapper\n' > "$dest/agents/codebase-mapper.md"
printf 'old qa\n' > "$dest/agents/qa-tester.md"
printf 'old kit note\n' > "$dest/cc-kit.md"
printf 'old lock\n' > "$dest/lock-records.sh"
for name in "${retired[@]}"; do
  mkdir -p "$dest/skills/$name"
  printf 'old %s\n' "$name" > "$dest/skills/$name/SKILL.md"
done
printf '%s\n' '{"permissions":{"deny":["Bash(git push:*)","Edit(records/**)","Bash(curl:*)"]}}' > "$dest/settings.json"
printf 'set -g history-limit 1000\n' > "$home/.tmux.conf"

out="$(HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/vm-setup.sh")"
printf '%s\n' "$out"

echo "$out" | grep -q 'Installed skills' || fail "setup did not report skills"
echo "$out" | grep -q 'tmux new-session -s interview' || fail "missing tmux suggestion"
if echo "$out" | grep -q 'interview-runbook'; then
  fail "setup output names interview-runbook"
fi
if echo "$out" | grep 'lock-records' | grep -v 'removed' | grep -q .; then
  fail "setup output tells the user to run lock-records"
fi
if echo "$out" | grep 'tmux new-session' | grep -Eq 'nano|timer\.sh|interview-runbook'; then
  fail "tmux suggestion opens the runbook or a timer"
fi
[ ! -e "$home/interview-runbook.md" ] || fail "setup copied the runbook onto the VM"
[ ! -e "$dest/cc-kit.md" ] || fail "setup left cc-kit.md"
cmp -s "$dest/CLAUDE.md" "$tmp/user-claude.before" || fail "user CLAUDE.md changed"
cmp -s "$proj/CLAUDE.md" "$tmp/proj-claude.before" || fail "project CLAUDE.md changed"
[ ! -e "$dest/commands/explain.md" ] || fail "commands/explain.md still installed"
find "$dest/commands" -name 'explain.md.bak.*' | grep -q . || fail "explain.md was not moved aside"
[ ! -e "$dest/commands/question.md" ] || fail "commands/question.md still installed"
[ ! -e "$dest/agents/codebase-mapper.md" ] || fail "codebase-mapper still installed"
[ ! -e "$dest/agents/qa-tester.md" ] || fail "qa-tester still installed"
[ ! -e "$dest/lock-records.sh" ] || fail "lock-records.sh left in the Claude config"
for name in "${retired[@]}"; do
  [ ! -e "$dest/skills/$name" ] || fail "$name was installed"
done

for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$dest/skills/$name/SKILL.md" || fail "skill $name was not copied verbatim"
done

python3 - "$dest/settings.json" <<'PY'
import json, sys
deny = json.load(open(sys.argv[1]))["permissions"]["deny"]
need = ["Bash(git push:*)", "Bash(scp:*)", "Bash(rsync:*)", "Bash(sftp:*)", "Edit(records/**)", "Bash(curl:*)"]
missing = [r for r in need if r not in deny]
extra = [r for r in deny if r not in need]
if missing or extra:
    raise SystemExit("deny rules %s missing %s extra %s" % (deny, missing, extra))
if deny.count("Bash(git push:*)") != 1:
    raise SystemExit("duplicate git push rule")
PY

grep -q 'set -g mouse on' "$home/.tmux.conf" || fail "mouse not set"
grep -q 'set -s set-clipboard on' "$home/.tmux.conf" || fail "set-clipboard not set"
grep -q '# BEGIN cc-kit tmux' "$home/.tmux.conf" || fail "tmux block not marked"
grep -q 'history-limit 1000' "$home/.tmux.conf" || fail "existing tmux line was dropped"
# one of each required setting
[ "$(grep -c 'set -g mouse on' "$home/.tmux.conf")" -eq 1 ] || fail "mouse duplicated"
[ "$(grep -c 'set -s set-clipboard on' "$home/.tmux.conf")" -eq 1 ] || fail "clipboard duplicated"

before="$(cat "$home/.tmux.conf")"
HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/vm-setup.sh" >/dev/null
cmp -s "$dest/CLAUDE.md" "$tmp/user-claude.before" || fail "second run changed CLAUDE.md"
[ "$(grep -c '# BEGIN cc-kit tmux' "$home/.tmux.conf")" -eq 1 ] || fail "second run duplicated the tmux block"
[ "$before" = "$(cat "$home/.tmux.conf")" ] || fail "second run changed tmux.conf"

# both settings already present, no marker: leave the file alone
printf 'set -g mouse on\nset -s set-clipboard on\n' > "$home/.tmux.conf"
HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/vm-setup.sh" >/dev/null
[ "$(grep -c 'set -g mouse on' "$home/.tmux.conf")" -eq 1 ] || fail "pre-set mouse was duplicated"
[ "$(grep -c 'set -s set-clipboard on' "$home/.tmux.conf")" -eq 1 ] || fail "pre-set clipboard was duplicated"
grep -q 'BEGIN cc-kit tmux' "$home/.tmux.conf" && fail "block added when settings already existed"

# fresh file
rm -f "$home/.tmux.conf"
HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/vm-setup.sh" >/dev/null
grep -q 'set -g mouse on' "$home/.tmux.conf" || fail "fresh tmux.conf missing mouse"
grep -q 'set -s set-clipboard on' "$home/.tmux.conf" || fail "fresh tmux.conf missing clipboard"

# fresh Claude dir: do not create CLAUDE.md, do not add records denies
fresh="$tmp/fresh"
mkdir -p "$fresh/home"
HOME="$fresh/home" CLAUDE_CONFIG_DIR="$fresh/home/.claude" bash "$root/install.sh" >/dev/null
[ ! -e "$fresh/home/.claude/CLAUDE.md" ] || fail "install created CLAUDE.md"
[ ! -e "$fresh/home/interview-runbook.md" ] || fail "install copied the runbook"
[ ! -e "$fresh/home/.claude/cc-kit.md" ] || fail "install created cc-kit.md"
[ ! -d "$fresh/home/.claude/agents" ] || fail "install created agents"
[ ! -e "$fresh/home/.claude/lock-records.sh" ] || fail "install wrote lock-records.sh"
python3 - "$fresh/home/.claude/settings.json" <<'PY'
import json, sys
deny = json.load(open(sys.argv[1]))["permissions"]["deny"]
want = ["Bash(git push:*)", "Bash(scp:*)", "Bash(rsync:*)", "Bash(sftp:*)"]
if deny != want:
    raise SystemExit("fresh deny %s" % deny)
PY

# --- missing nano: try the package manager, then fail closed ---
bindir="$tmp/bin"
mkdir -p "$bindir"
cat > "$bindir/sudo" <<'EOF'
#!/bin/sh
if [ "$1" = "-n" ]; then
  exit 0
fi
exec "$@"
EOF
cat > "$bindir/apt-get" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> "$tmp/apt.log"
exit 0
EOF
chmod +x "$bindir/sudo" "$bindir/apt-get"
for cmd in dirname id env grep tail cat chmod cp mkdir mktemp date python3 cmp mv find head dd stat rm; do
  ln -s "$(command -v "$cmd")" "$bindir/$cmd"
done
miss_home="$tmp/miss/home"
mkdir -p "$miss_home"
set +e
PATH="$bindir" HOME="$miss_home" CLAUDE_CONFIG_DIR="$miss_home/.claude" /bin/bash "$root/vm-setup.sh" >"$tmp/miss.out" 2>"$tmp/miss.err"
miss_ec=$?
set -e
[ "$miss_ec" -ne 0 ] || fail "missing nano/tmux setup succeeded"
grep -q 'install -y -qq nano tmux' "$tmp/apt.log" || fail "did not try to install nano and tmux: $(cat "$tmp/apt.log" 2>/dev/null)"
[ ! -e "$miss_home/interview-runbook.md" ] || fail "failed setup still copied the runbook"
[ ! -e "$miss_home/.claude/CLAUDE.md" ] || fail "failed setup created CLAUDE.md"

# --- bootstrap paste path: kit files only, then vm-setup from that kit ---
bhome="$tmp/boot/home"
bdest="$bhome/.claude"
mkdir -p "$bdest/commands" "$bdest/agents" "$bdest/skills/design-alts"
printf '# keep\n' > "$bdest/CLAUDE.md"
cp "$bdest/CLAUDE.md" "$tmp/boot-claude.before"
printf 'old\n' > "$bdest/commands/explain.md"
printf 'old\n' > "$bdest/skills/design-alts/SKILL.md"
printf 'old\n' > "$bdest/lock-records.sh"
rm -f "$bhome/.tmux.conf"
HOME="$bhome" bash "$root/bootstrap-paste.sh" >"$tmp/boot.out"
cmp -s "$bdest/CLAUDE.md" "$tmp/boot-claude.before" || fail "bootstrap changed CLAUDE.md"
[ ! -e "$bhome/interview-runbook.md" ] || fail "bootstrap copied the runbook"
[ ! -e "$bhome/cc-kit/interview-runbook.md" ] || fail "bootstrap wrote the runbook into the kit"
[ ! -e "$bhome/cc-kit/lock-records.sh" ] || fail "bootstrap wrote lock-records.sh"
[ ! -e "$bhome/cc-kit/CLAUDE.md" ] || fail "bootstrap wrote a kit CLAUDE.md"
[ ! -d "$bhome/cc-kit/agents" ] || fail "bootstrap wrote agents"
[ ! -d "$bhome/cc-kit/commands" ] || fail "bootstrap wrote commands"
[ -e "$bdest/commands/explain.md" ] || fail "bootstrap installed before vm-setup"
[ -e "$bdest/skills/design-alts/SKILL.md" ] || fail "bootstrap removed skills before vm-setup"
for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$bhome/cc-kit/skills/$name/SKILL.md" || fail "bootstrap skill $name differs"
done
cmp -s "$root/vm-setup.sh" "$bhome/cc-kit/vm-setup.sh" || fail "bootstrap vm-setup.sh differs"
cmp -s "$root/install.sh" "$bhome/cc-kit/install.sh" || fail "bootstrap install.sh differs"
cmp -s "$root/preflight.sh" "$bhome/cc-kit/preflight.sh" || fail "bootstrap preflight.sh differs"
cmp -s "$root/settings.json" "$bhome/cc-kit/settings.json" || fail "bootstrap settings.json differs"
[ -x "$bhome/cc-kit/vm-setup.sh" ] || fail "bootstrap vm-setup.sh is not executable"
if grep -q 'interview-runbook' "$tmp/boot.out"; then
  fail "bootstrap output names interview-runbook"
fi
if grep -qE 'https?://|wget |curl ' "$tmp/boot.out"; then
  fail "bootstrap output fetches the repo"
fi

HOME="$bhome" CLAUDE_CONFIG_DIR="$bdest" bash "$bhome/cc-kit/vm-setup.sh" >"$tmp/boot-setup.out"
cmp -s "$bdest/CLAUDE.md" "$tmp/boot-claude.before" || fail "pasted vm-setup changed CLAUDE.md"
[ ! -e "$bdest/commands/explain.md" ] || fail "pasted vm-setup left commands/explain.md"
[ ! -e "$bdest/skills/design-alts" ] || fail "pasted vm-setup left design-alts"
[ ! -e "$bdest/lock-records.sh" ] || fail "pasted vm-setup left lock-records.sh"
[ ! -d "$bdest/agents" ] || [ -z "$(find "$bdest/agents" -type f)" ] || fail "pasted vm-setup installed agents"
for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$bdest/skills/$name/SKILL.md" || fail "pasted setup skill $name differs"
done
grep -q 'set -g mouse on' "$bhome/.tmux.conf" || fail "bootstrap vm-setup tmux missing mouse"
grep -q 'set -s set-clipboard on' "$bhome/.tmux.conf" || fail "bootstrap vm-setup tmux missing clipboard"
if grep -q 'interview-runbook' "$tmp/boot-setup.out"; then
  fail "pasted vm-setup output names interview-runbook"
fi
if grep 'lock-records' "$tmp/boot-setup.out" | grep -v 'removed' | grep -q .; then
  fail "pasted vm-setup output tells the user to run lock-records"
fi
python3 - "$bdest/settings.json" <<'PY'
import json, sys
deny = json.load(open(sys.argv[1]))["permissions"]["deny"]
want = ["Bash(git push:*)", "Bash(scp:*)", "Bash(rsync:*)", "Bash(sftp:*)"]
if deny != want:
    raise SystemExit("bootstrap deny %s" % deny)
PY
bash "$root/tools/gen-bootstrap.sh" --check >/dev/null || fail "bootstrap-paste.sh is stale"

echo "ok"
