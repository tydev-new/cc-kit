#!/usr/bin/env bash
# Covers vm-setup.sh, install.sh, lock-records.sh, and bootstrap-paste.sh.
# Uses a fake HOME. Does not start Claude, tmux, or a timer.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail() { echo "FAIL: $*" >&2; exit 1; }

skills=(
  explore-overview
  explore-slice
  design-alts
  design-decide
  design-plan
  build-slice
  explain
)

for name in "${skills[@]}"; do
  skill="$root/skills/$name/SKILL.md"
  [ -f "$skill" ] || fail "missing $skill"
  grep -q '^disable-model-invocation: true$' "$skill" || fail "$name missing disable-model-invocation"
done
[ -f "$root/interview-runbook.md" ] || fail "runbook missing from the repo"
[ ! -e "$root/CLAUDE.md" ] || fail "kit CLAUDE.md should not be shipped"
[ ! -e "$root/cc-kit.md" ] || fail "cc-kit.md should not be shipped"

# --- vm-setup: skills, no CLAUDE.md, no runbook, tmux merge ---
home="$tmp/home"
dest="$home/.claude"
proj="$tmp/proj"
mkdir -p "$home" "$dest/commands" "$proj/records" "$proj/data" "$proj/extracted"
printf '# user rules\nkeep me\n' > "$dest/CLAUDE.md"
printf '# ode project\n' > "$proj/CLAUDE.md"
cp "$dest/CLAUDE.md" "$tmp/user-claude.before"
cp "$proj/CLAUDE.md" "$tmp/proj-claude.before"
printf 'old explain command\n' > "$dest/commands/explain.md"
printf '%s\n' '{"permissions":{"deny":["Bash(git push:*)","Edit(records/**)","Bash(curl:*)"]}}' > "$dest/settings.json"
printf 'set -g history-limit 1000\n' > "$home/.tmux.conf"
echo secret > "$proj/records/a.csv"
chmod 644 "$proj/records/a.csv"

out="$(HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/vm-setup.sh")"
printf '%s\n' "$out"

echo "$out" | grep -q 'Installed skills' || fail "setup did not report skills"
echo "$out" | grep -q 'tmux new-session -s interview' || fail "missing tmux suggestion"
if echo "$out" | grep -q 'interview-runbook'; then
  fail "setup output names interview-runbook"
fi
if echo "$out" | grep 'tmux new-session' | grep -Eq 'nano|timer\.sh|interview-runbook'; then
  fail "tmux suggestion opens the runbook or a timer"
fi
[ ! -e "$home/interview-runbook.md" ] || fail "setup copied the runbook onto the VM"
[ ! -e "$dest/cc-kit.md" ] || fail "setup wrote cc-kit.md"
cmp -s "$dest/CLAUDE.md" "$tmp/user-claude.before" || fail "user CLAUDE.md changed"
cmp -s "$proj/CLAUDE.md" "$tmp/proj-claude.before" || fail "project CLAUDE.md changed"
[ ! -e "$dest/commands/explain.md" ] || fail "commands/explain.md still installed"
find "$dest/commands" -name 'explain.md.bak.*' | grep -q . || fail "explain.md was not moved aside"
[ ! -d "$dest/agents" ] || fail "agents directory was created"
[ ! -e "$dest/skills/inspect-records/SKILL.md" ] || fail "inspect-records was installed"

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
python3 - "$fresh/home/.claude/settings.json" <<'PY'
import json, sys
deny = json.load(open(sys.argv[1]))["permissions"]["deny"]
want = ["Bash(git push:*)", "Bash(scp:*)", "Bash(rsync:*)", "Bash(sftp:*)"]
if deny != want:
    raise SystemExit("fresh deny %s" % deny)
PY

# --- lock-records: path required, no folder guessing, refuse databases ---
echo d > "$proj/data/d.txt"
echo e > "$proj/extracted/e.txt"
chmod -R u+w "$proj/records" "$proj/data" "$proj/extracted"
(
  cd "$proj"
  set +e
  bash "$root/lock-records.sh" >"$tmp/lock-none.out" 2>"$tmp/lock-none.err"
  echo $? > "$tmp/lock-none.ec"
)
[ "$(cat "$tmp/lock-none.ec")" -ne 0 ] || fail "lock-records with no path succeeded"
grep -q 'does not guess' "$tmp/lock-none.err" || fail "no-path message missing"
[ -w "$proj/records/a.csv" ] || fail "no-path lock changed records/"
[ -w "$proj/data/d.txt" ] || fail "no-path lock changed data/"
[ -w "$proj/extracted/e.txt" ] || fail "no-path lock changed extracted/"

mix="$tmp/mix"
mkdir -p "$mix/sub"
echo hello > "$mix/notes.csv"
python3 - "$mix/ledger.db" "$mix/hidden" <<'PY'
import sqlite3, sys
for path in sys.argv[1:]:
    con = sqlite3.connect(path)
    con.execute("create table t(x)")
    con.commit()
    con.close()
PY
echo '{ }' > "$mix/not-a-db.json"
mode_db="$(stat -c %a "$mix/ledger.db")"
mode_hidden="$(stat -c %a "$mix/hidden")"
set +e
bash "$root/lock-records.sh" "$mix" >"$tmp/lock-mix.out" 2>"$tmp/lock-mix.err"
mix_ec=$?
set -e
[ "$mix_ec" -eq 0 ] || fail "mixed tree lock failed: $(cat "$tmp/lock-mix.err")"
[ ! -w "$mix/notes.csv" ] || fail "csv was left writable"
[ ! -w "$mix" ] || fail "directory was left writable"
[ "$(stat -c %a "$mix/ledger.db")" = "$mode_db" ] || fail "ledger.db mode changed"
[ "$(stat -c %a "$mix/hidden")" = "$mode_hidden" ] || fail "extensionless sqlite mode changed"
grep -q '/tmp/' "$tmp/lock-mix.err" || fail "db refusal did not hint at /tmp"
grep -q 'refused' "$tmp/lock-mix.err" || fail "db refusal missing"

set +e
bash "$root/lock-records.sh" "$mix/ledger.db" >"$tmp/lock-db.out" 2>"$tmp/lock-db.err"
db_ec=$?
set -e
[ "$db_ec" -ne 0 ] || fail "locking a database file succeeded"
[ "$(stat -c %a "$mix/ledger.db")" = "$mode_db" ] || fail "direct db lock changed the mode"
grep -q '/tmp/' "$tmp/lock-db.err" || fail "direct db refusal missing /tmp hint"

bash "$root/lock-records.sh" --unlock "$mix" >/dev/null
[ -w "$mix/notes.csv" ] || fail "unlock did not restore the csv"
[ "$(stat -c %a "$mix/ledger.db")" = "$mode_db" ] || fail "unlock changed the database mode"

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
for cmd in dirname id env grep tail cat chmod cp mkdir mktemp date python3 cmp mv find head dd stat; do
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

# --- bootstrap paste path ---
bhome="$tmp/boot/home"
bdest="$bhome/.claude"
mkdir -p "$bdest/commands"
printf '# keep\n' > "$bdest/CLAUDE.md"
cp "$bdest/CLAUDE.md" "$tmp/boot-claude.before"
printf 'old\n' > "$bdest/commands/explain.md"
rm -f "$bhome/.tmux.conf"
HOME="$bhome" CLAUDE_CONFIG_DIR="$bdest" bash "$root/bootstrap-paste.sh" >"$tmp/boot.out"
cmp -s "$bdest/CLAUDE.md" "$tmp/boot-claude.before" || fail "bootstrap changed CLAUDE.md"
[ ! -e "$bhome/interview-runbook.md" ] || fail "bootstrap copied the runbook"
[ ! -d "$bdest/agents" ] || fail "bootstrap created agents"
[ ! -e "$bdest/commands/explain.md" ] || fail "bootstrap left commands/explain.md"
[ ! -e "$bdest/skills/inspect-records/SKILL.md" ] || fail "bootstrap installed inspect-records"
for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$bdest/skills/$name/SKILL.md" || fail "bootstrap skill $name differs"
done
grep -q 'set -g mouse on' "$bhome/.tmux.conf" || fail "bootstrap tmux missing mouse"
grep -q 'set -s set-clipboard on' "$bhome/.tmux.conf" || fail "bootstrap tmux missing clipboard"
if grep -q 'interview-runbook' "$tmp/boot.out"; then
  fail "bootstrap output names interview-runbook"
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
