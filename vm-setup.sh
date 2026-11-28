#!/usr/bin/env bash
# Installs the few tools the kit leans on (tmux, ripgrep, jq) and a tmux config.
# Safe to re-run. Package installs need root or sudo; without them they are skipped.
# Run preflight.sh afterwards to see what is available.
set -uo pipefail

PKGS="tmux ripgrep jq"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
  SUDO="sudo"
else
  SUDO="unavailable"
fi

# Remaining args = packages. $1 = installer command (split into words on purpose).
install_pkgs() {
  local cmd="$1"; shift
  if $SUDO $cmd "$@"; then return 0; fi
  echo "Bulk install failed; trying packages one at a time."
  for p in "$@"; do
    if $SUDO $cmd "$p" >/dev/null 2>&1; then echo "  ok    $p"; else echo "  skip  $p (not available)"; fi
  done
}

echo "== Installing packages: $PKGS"
if [ "$SUDO" = "unavailable" ]; then
  echo "Not root and no passwordless sudo: skipping package installs."
elif command -v apt-get >/dev/null 2>&1; then
  $SUDO apt-get update -qq
  install_pkgs "env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq" $PKGS
elif command -v dnf >/dev/null 2>&1; then
  install_pkgs "dnf install -y -q" $PKGS
elif command -v yum >/dev/null 2>&1; then
  install_pkgs "yum install -y -q" $PKGS
else
  echo "No apt-get, dnf or yum found: skipping package installs."
fi

if [ ! -e "$HOME/.tmux.conf" ]; then
  printf 'set -g mouse on\nset -g history-limit 50000\n' > "$HOME/.tmux.conf"
  echo "wrote ~/.tmux.conf (mouse scrolling, long history)"
fi

echo
echo "Next:"
echo "  bash ~/cc-kit/preflight.sh    # what is available here (read-only)"
echo "  bash ~/cc-kit/install.sh      # Claude Code config"
echo "  tmux new -s work              # reattach after a drop: tmux attach -t work"
