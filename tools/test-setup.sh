#!/usr/bin/env bash
# Covers setup.sh, including a piped run, a re-run, deny-rule merge, and --check.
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

link_cmd() {
  local dir="$1" cmd="$2" src
  src="$(command -v "$cmd")" || fail "host is missing $cmd"
  ln -sf "$src" "$dir/$cmd"
}

stub_ok() {
  printf '#!/bin/sh\nexit 0\n' > "$1/$2"
  chmod +x "$1/$2"
}

extract_skill() { # $1 name, $2 dest file
  local name="$1" dest="$2" marker="CCKIT_SKILL_${name}"
  awk -v marker="$marker" '
    index($0, "<<" "\047" marker "\047") { grab=1; next }
    grab && $0 == marker { exit }
    grab { print }
  ' "$root/setup.sh" > "$dest"
}

for name in "${skills[@]}"; do
  skill="$root/skills/$name/SKILL.md"
  [ -f "$skill" ] || fail "missing $skill"
  grep -q '^disable-model-invocation: true$' "$skill" || fail "$name missing disable-model-invocation"
  extract_skill "$name" "$tmp/embedded.md"
  cmp -s "$tmp/embedded.md" "$skill" || fail "embedded $name does not match skills/$name/SKILL.md"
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
[ ! -e "$root/vm-setup.sh" ] || fail "vm-setup.sh is still in the kit"
[ ! -e "$root/install.sh" ] || fail "install.sh is still in the kit"
[ ! -e "$root/preflight.sh" ] || fail "preflight.sh is still in the kit"
[ ! -e "$root/settings.json" ] || fail "settings.json is still in the kit"
[ ! -e "$root/tools/gen-bootstrap.sh" ] || fail "gen-bootstrap.sh is still in the kit"
if grep -RIn --exclude-dir=records --exclude=test-setup.sh -E '\bOde\b|pre-read|official score|official schedule' "$root"; then
  fail "company name or an official pre-read phrase remains"
fi
if grep -RIn --exclude-dir=records --exclude=test-setup.sh -F 'private repo' "$root"; then
  fail "stale private repo wording"
fi
[ -f "$root/setup.sh" ] || fail "setup.sh missing"
[ ! -e "$root/bootstrap-paste.sh" ] || fail "bootstrap-paste.sh is still in the kit"
if grep -RIn --exclude-dir=records --exclude=test-setup.sh -F 'bootstrap-paste' "$root"; then
  fail "bootstrap-paste.sh is still referenced"
fi
grep -q 'wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash' "$root/interview-runbook.md" || fail "runbook missing the wget setup line"
grep -q 'No internet on the VM: paste setup.sh into the shell instead.' "$root/interview-runbook.md" || fail "runbook missing the paste note"
grep -q 'wget -qO- https://raw.githubusercontent.com/tydev-new/cc-kit/main/setup.sh | bash' "$root/README.md" || fail "README missing the wget setup line"
if grep -q 'interview-runbook' "$root/setup.sh"; then
  fail "setup.sh names interview-runbook"
fi
for rule in 'Bash(git push:*)' 'Bash(scp:*)' 'Bash(rsync:*)' 'Bash(sftp:*)'; do
  grep -qF "$rule" "$root/setup.sh" || fail "setup.sh missing inline deny rule $rule"
done
for doc in README.md cases/README.md interview-runbook.md setup.sh; do
  if grep -nE 'vm-setup\.sh|install\.sh|preflight\.sh|gen-bootstrap|bash ~/cc-kit/preflight\.sh' "$root/$doc"; then
    fail "$doc still names a removed installer"
  fi
done

mkdir -p "$tmp/empty"

# --- setup: skills, no CLAUDE.md, no runbook, tmux merge, retired leftovers removed ---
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

(
  cd "$tmp/empty"
  HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/setup.sh" >"$tmp/run.out"
)
out="$(cat "$tmp/run.out")"
printf '%s\n' "$out"

echo "$out" | grep -q 'Installed skills' || fail "setup did not report skills"
echo "$out" | grep -q 'tmux new-session -s interview' || fail "missing tmux suggestion"
echo "$out" | grep -q 'Start Claude yourself' || fail "setup does not tell you to start Claude"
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
[ ! -e "$home/cc-kit" ] || fail "setup wrote ~/cc-kit"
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
[ "$(grep -c 'set -g mouse on' "$home/.tmux.conf")" -eq 1 ] || fail "mouse duplicated"
[ "$(grep -c 'set -s set-clipboard on' "$home/.tmux.conf")" -eq 1 ] || fail "clipboard duplicated"

before="$(cat "$home/.tmux.conf")"
cp "$dest/settings.json" "$tmp/settings.before-rerun"
(
  cd "$tmp/empty"
  HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/setup.sh" >/dev/null
)
cmp -s "$dest/CLAUDE.md" "$tmp/user-claude.before" || fail "second run changed CLAUDE.md"
cmp -s "$dest/settings.json" "$tmp/settings.before-rerun" || fail "second run rewrote settings.json"
[ "$(grep -c '# BEGIN cc-kit tmux' "$home/.tmux.conf")" -eq 1 ] || fail "second run duplicated the tmux block"
[ "$before" = "$(cat "$home/.tmux.conf")" ] || fail "second run changed tmux.conf"
if find "$dest/skills" -name '*.bak.*' | grep -q .; then
  fail "second run backed up unchanged skills"
fi

# both settings already present, no marker: leave the file alone
printf 'set -g mouse on\nset -s set-clipboard on\n' > "$home/.tmux.conf"
(
  cd "$tmp/empty"
  HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/setup.sh" >/dev/null
)
[ "$(grep -c 'set -g mouse on' "$home/.tmux.conf")" -eq 1 ] || fail "pre-set mouse was duplicated"
[ "$(grep -c 'set -s set-clipboard on' "$home/.tmux.conf")" -eq 1 ] || fail "pre-set clipboard was duplicated"
grep -q 'BEGIN cc-kit tmux' "$home/.tmux.conf" && fail "block added when settings already existed"

# fresh file
rm -f "$home/.tmux.conf"
(
  cd "$tmp/empty"
  HOME="$home" CLAUDE_CONFIG_DIR="$dest" bash "$root/setup.sh" >/dev/null
)
grep -q 'set -g mouse on' "$home/.tmux.conf" || fail "fresh tmux.conf missing mouse"
grep -q 'set -s set-clipboard on' "$home/.tmux.conf" || fail "fresh tmux.conf missing clipboard"

# --- missing nano and tmux: try the package manager, then fail closed ---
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
  link_cmd "$bindir" "$cmd"
done
miss_home="$tmp/miss/home"
mkdir -p "$miss_home"
set +e
(
  cd "$tmp/empty"
  PATH="$bindir" HOME="$miss_home" CLAUDE_CONFIG_DIR="$miss_home/.claude" /bin/bash "$root/setup.sh" >"$tmp/miss.out" 2>"$tmp/miss.err"
)
miss_ec=$?
set -e
[ "$miss_ec" -ne 0 ] || fail "missing nano/tmux setup succeeded"
grep -q 'install -y -qq nano tmux' "$tmp/apt.log" || fail "did not try to install nano and tmux: $(cat "$tmp/apt.log" 2>/dev/null)"
grep -q 'missing    nano tmux; installing' "$tmp/miss.out" || fail "did not say both tools were missing"
[ ! -e "$miss_home/interview-runbook.md" ] || fail "failed setup still copied the runbook"
[ ! -e "$miss_home/cc-kit" ] || fail "failed setup wrote ~/cc-kit"
[ ! -e "$miss_home/.claude/CLAUDE.md" ] || fail "failed setup created CLAUDE.md"

# --- only tmux is missing: install that one, leave nano alone ---
onebin="$tmp/onebin"
mkdir -p "$onebin"
cat > "$onebin/sudo" <<'EOF'
#!/bin/sh
if [ "$1" = "-n" ]; then
  exit 0
fi
exec "$@"
EOF
cat > "$onebin/apt-get" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> "$tmp/one-apt.log"
exit 0
EOF
chmod +x "$onebin/sudo" "$onebin/apt-get"
stub_ok "$onebin" nano
for cmd in dirname id env grep tail cat chmod cp mkdir mktemp date python3 cmp mv find head dd stat rm; do
  link_cmd "$onebin" "$cmd"
done
one_home="$tmp/one/home"
mkdir -p "$one_home"
set +e
(
  cd "$tmp/empty"
  PATH="$onebin" HOME="$one_home" CLAUDE_CONFIG_DIR="$one_home/.claude" /bin/bash "$root/setup.sh" >"$tmp/one.out" 2>"$tmp/one.err"
)
one_ec=$?
set -e
[ "$one_ec" -ne 0 ] || fail "tmux-only install succeeded without tmux on PATH"
grep -q 'found      nano ' "$tmp/one.out" || fail "did not report nano as found"
grep -q 'missing    tmux; installing' "$tmp/one.out" || fail "did not install only tmux"
grep -qx 'install -y -qq tmux' "$tmp/one-apt.log" || fail "apt was not asked for tmux alone: $(cat "$tmp/one-apt.log" 2>/dev/null)"
if grep 'install -y' "$tmp/one-apt.log" | grep -q nano; then
  fail "apt was asked for nano when it was already present"
fi
grep -q 'FAILED    tmux is still not on PATH' "$tmp/one.err" || fail "missing tmux did not fail closed"

# --- both nano and tmux present: do not call the package manager or sudo to install ---
bothbin="$tmp/bothbin"
bothlog="$tmp/bothlog"
mkdir -p "$bothbin" "$bothlog"
cat > "$bothbin/sudo" <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> "$bothlog/sudo.log"
if [ "\$1" = "-n" ]; then
  exit 0
fi
exec "\$@"
EOF
for mgr in apt-get dnf yum apk; do
  cat > "$bothbin/$mgr" <<EOF
#!/bin/sh
printf '%s\n' "$mgr \$*" >> "$bothlog/pkg.log"
exit 0
EOF
  chmod +x "$bothbin/$mgr"
done
chmod +x "$bothbin/sudo"
for cmd in nano tmux rg jq; do
  stub_ok "$bothbin" "$cmd"
done
for cmd in dirname id env grep tail cat chmod cp mkdir mktemp date python3 cmp mv find head dd stat rm ls git tput wc; do
  link_cmd "$bothbin" "$cmd"
done
both_home="$tmp/both/home"
both_dest="$both_home/.claude"
mkdir -p "$both_home"
(
  cd "$tmp/empty"
  PATH="$bothbin" HOME="$both_home" CLAUDE_CONFIG_DIR="$both_dest" /bin/bash "$root/setup.sh" >"$tmp/both.out"
)
grep -q 'found      nano ' "$tmp/both.out" || fail "both-present run did not report nano found"
grep -q 'found      tmux ' "$tmp/both.out" || fail "both-present run did not report tmux found"
if grep -q 'missing    ' "$tmp/both.out"; then
  fail "both-present run tried to install: $(grep 'missing    ' "$tmp/both.out")"
fi
if grep -q 'installing' "$tmp/both.out"; then
  fail "both-present run said it was installing"
fi
if grep -E -q '^installed  (nano|tmux) ' "$tmp/both.out"; then
  fail "both-present run reported an install"
fi
[ ! -s "$bothlog/pkg.log" ] || fail "package manager ran when nano and tmux were present: $(cat "$bothlog/pkg.log")"
[ "$(grep -c . "$bothlog/sudo.log")" -eq 1 ] || fail "sudo was used for more than the preflight probe: $(cat "$bothlog/sudo.log")"
grep -qx -- '-n true' "$bothlog/sudo.log" || fail "unexpected sudo call: $(cat "$bothlog/sudo.log")"
for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$both_dest/skills/$name/SKILL.md" || fail "both-present skill $name differs"
done
: > "$bothlog/sudo.log"
: > "$bothlog/pkg.log"
before_both_tmux="$(cat "$both_home/.tmux.conf")"
(
  cd "$tmp/empty"
  PATH="$bothbin" HOME="$both_home" CLAUDE_CONFIG_DIR="$both_dest" /bin/bash "$root/setup.sh" >/dev/null
)
[ ! -s "$bothlog/pkg.log" ] || fail "second run called the package manager: $(cat "$bothlog/pkg.log")"
[ "$(grep -c . "$bothlog/sudo.log")" -eq 1 ] || fail "second run used sudo to install: $(cat "$bothlog/sudo.log")"
[ "$before_both_tmux" = "$(cat "$both_home/.tmux.conf")" ] || fail "second both-present run changed tmux.conf"

# --- python3 missing: skills still install, deny rules are skipped with the fallback ---
nopy="$tmp/nopy"
mkdir -p "$nopy"
for cmd in dirname id env grep tail cat chmod cp mkdir mktemp date cmp mv find head dd stat rm ls git tput wc nano tmux rg jq; do
  if [ "$cmd" = nano ] || [ "$cmd" = tmux ] || [ "$cmd" = rg ] || [ "$cmd" = jq ]; then
    stub_ok "$nopy" "$cmd"
  else
    link_cmd "$nopy" "$cmd"
  fi
done
nopy_home="$tmp/nopy/home"
nopy_dest="$nopy_home/.claude"
mkdir -p "$nopy_home"
(
  cd "$tmp/empty"
  PATH="$nopy" HOME="$nopy_home" CLAUDE_CONFIG_DIR="$nopy_dest" /bin/bash "$root/setup.sh" >"$tmp/nopy.out"
)
grep -qF "python3 not found: skipped the deny rules. Add Bash(git push:*), Bash(scp:*), Bash(rsync:*), and Bash(sftp:*) to $nopy_dest/settings.json by hand." "$tmp/nopy.out" || fail "python3 fallback message changed"
[ ! -e "$nopy_dest/settings.json" ] || fail "python3 fallback still wrote settings.json"
for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$nopy_dest/skills/$name/SKILL.md" || fail "python3 fallback skipped skill $name"
done
grep -q 'cc-kit is ready' "$tmp/nopy.out" || fail "python3 fallback did not finish setup"

# --- setup.sh --check is preflight only ---
check_home="$tmp/check/home"
mkdir -p "$check_home"
(
  cd "$tmp/empty"
  HOME="$check_home" bash "$root/setup.sh" --check >"$tmp/check.out"
)
grep -q '^== tools$' "$tmp/check.out" || fail "--check missing tools section"
grep -q '^== versions$' "$tmp/check.out" || fail "--check missing versions section"
grep -q '^== repo$' "$tmp/check.out" || fail "--check missing repo section"
grep -q '^== terminal$' "$tmp/check.out" || fail "--check missing terminal section"
if grep -q 'Installed skills' "$tmp/check.out"; then
  fail "--check installed skills"
fi
if grep -q 'cc-kit is ready' "$tmp/check.out"; then
  fail "--check printed the install finish line"
fi
[ ! -e "$check_home/.claude" ] || fail "--check created a Claude config"
[ ! -e "$check_home/.tmux.conf" ] || fail "--check wrote tmux.conf"
[ ! -e "$check_home/cc-kit" ] || fail "--check wrote ~/cc-kit"
(
  cd "$tmp/empty"
  cat "$root/setup.sh" | HOME="$check_home" bash -s -- --check >"$tmp/check-pipe.out"
)
grep -q '^== tools$' "$tmp/check-pipe.out" || fail "piped --check missing tools section"
[ ! -e "$check_home/.claude" ] || fail "piped --check created a Claude config"

# --- setup.sh: piped into bash, HOME is a temp dir, then a file re-run ---
bhome="$tmp/boot/home"
bdest="$bhome/.claude"
mkdir -p "$bdest/commands" "$bdest/agents" "$bdest/skills/design-alts" "$tmp/run"
printf '# keep\n' > "$bdest/CLAUDE.md"
cp "$bdest/CLAUDE.md" "$tmp/boot-claude.before"
printf 'old\n' > "$bdest/commands/explain.md"
printf 'old\n' > "$bdest/skills/design-alts/SKILL.md"
printf 'old\n' > "$bdest/lock-records.sh"
printf 'old kit note\n' > "$bdest/cc-kit.md"
rm -f "$bhome/.tmux.conf"
(
  cd "$tmp/run"
  cat "$root/setup.sh" | HOME="$bhome" CLAUDE_CONFIG_DIR="$bdest" bash >"$tmp/boot.out"
)
cmp -s "$bdest/CLAUDE.md" "$tmp/boot-claude.before" || fail "setup changed CLAUDE.md"
[ ! -e "$bhome/interview-runbook.md" ] || fail "setup copied the runbook"
[ ! -e "$bhome/cc-kit" ] || fail "setup wrote ~/cc-kit"
[ ! -e "$bdest/cc-kit.md" ] || fail "setup left cc-kit.md"
[ ! -e "$bdest/commands/explain.md" ] || fail "setup left commands/explain.md"
find "$bdest/commands" -name 'explain.md.bak.*' | grep -q . || fail "setup did not move explain.md aside"
[ ! -e "$bdest/skills/design-alts" ] || fail "setup left design-alts"
[ ! -e "$bdest/lock-records.sh" ] || fail "setup left lock-records.sh"
[ ! -d "$bdest/agents" ] || [ -z "$(find "$bdest/agents" -type f)" ] || fail "setup installed agents"
for name in "${skills[@]}"; do
  cmp -s "$root/skills/$name/SKILL.md" "$bdest/skills/$name/SKILL.md" || fail "setup installed skill $name differs"
done
grep -q 'set -g mouse on' "$bhome/.tmux.conf" || fail "setup tmux missing mouse"
grep -q 'set -s set-clipboard on' "$bhome/.tmux.conf" || fail "setup tmux missing clipboard"
grep -q 'cc-kit is ready' "$tmp/boot.out" || fail "setup missing the finish message"
grep -q 'Start Claude yourself' "$tmp/boot.out" || fail "setup finish line does not say to start Claude"
grep -q '^== tools$' "$tmp/boot.out" || fail "setup did not run preflight"
grep -q 'Installed skills' "$tmp/boot.out" || fail "setup did not install skills"
nano_line="$(grep -n '== nano and tmux' "$tmp/boot.out" | head -1 | cut -d: -f1)"
skill_line="$(grep -n 'Installed skills' "$tmp/boot.out" | head -1 | cut -d: -f1)"
pre_line="$(grep -n '^== tools$' "$tmp/boot.out" | head -1 | cut -d: -f1)"
done_line="$(grep -n 'cc-kit is ready' "$tmp/boot.out" | head -1 | cut -d: -f1)"
[ -n "$nano_line" ] && [ -n "$skill_line" ] && [ -n "$pre_line" ] && [ -n "$done_line" ] || fail "setup output missing a stage"
[ "$nano_line" -lt "$skill_line" ] && [ "$skill_line" -lt "$pre_line" ] && [ "$pre_line" -lt "$done_line" ] || fail "setup stages out of order"
if grep -q 'interview-runbook' "$tmp/boot.out"; then
  fail "setup output names interview-runbook"
fi
if grep -qE 'https?://|wget |curl ' "$tmp/boot.out"; then
  fail "setup output fetches the repo"
fi
if grep 'lock-records' "$tmp/boot.out" | grep -v 'removed' | grep -q .; then
  fail "setup output tells the user to run lock-records"
fi
if grep 'tmux new-session' "$tmp/boot.out" | grep -Eq 'nano|timer\.sh|interview-runbook'; then
  fail "setup tmux suggestion opens the runbook or a timer"
fi
python3 - "$bdest/settings.json" <<'PY'
import json, sys
deny = json.load(open(sys.argv[1]))["permissions"]["deny"]
want = ["Bash(git push:*)", "Bash(scp:*)", "Bash(rsync:*)", "Bash(sftp:*)"]
if deny != want:
    raise SystemExit("setup deny %s" % deny)
PY

before_tmux="$(cat "$bhome/.tmux.conf")"
cp "$bdest/settings.json" "$tmp/boot-settings.before"
(
  cd "$tmp/run"
  HOME="$bhome" CLAUDE_CONFIG_DIR="$bdest" bash "$root/setup.sh" >"$tmp/boot2.out"
)
cmp -s "$bdest/CLAUDE.md" "$tmp/boot-claude.before" || fail "second setup changed CLAUDE.md"
cmp -s "$bdest/settings.json" "$tmp/boot-settings.before" || fail "second setup rewrote settings.json"
[ "$before_tmux" = "$(cat "$bhome/.tmux.conf")" ] || fail "second setup changed tmux.conf"
[ "$(grep -c 'set -g mouse on' "$bhome/.tmux.conf")" -eq 1 ] || fail "second setup duplicated mouse"
[ "$(grep -c 'set -s set-clipboard on' "$bhome/.tmux.conf")" -eq 1 ] || fail "second setup duplicated clipboard"
grep -q 'cc-kit is ready' "$tmp/boot2.out" || fail "second setup missing the finish message"
[ ! -e "$bdest/cc-kit.md" ] || fail "second setup created cc-kit.md"
[ ! -e "$bhome/cc-kit" ] || fail "second setup wrote ~/cc-kit"

echo "ok"
