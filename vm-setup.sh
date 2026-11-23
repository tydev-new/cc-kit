#!/usr/bin/env bash
# Installs command-line tools on the interview VM and prints what's available.
# Safe to re-run. Package installs need root or sudo; everything else works without.
# Usage: bash vm-setup.sh [--duckdb]
set -uo pipefail

want_duckdb=0
[ "${1:-}" = "--duckdb" ] && want_duckdb=1

export PATH="$HOME/.local/bin:$PATH"

PKGS_APT="tmux ripgrep fd-find jq tree bat sqlite3 miller cloc httpie htop"
PKGS_RPM="tmux ripgrep fd-find jq tree bat sqlite miller cloc httpie htop"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
else
  SUDO="unavailable"
fi

# $1 = installer command (split into words on purpose), remaining args = packages.
install_pkgs() {
  local cmd="$1"; shift
  if $SUDO $cmd "$@"; then return 0; fi
  echo "Bulk install failed; trying packages one at a time."
  for p in "$@"; do
    if $SUDO $cmd "$p" >/dev/null 2>&1; then echo "  ok    $p"; else echo "  skip  $p (not available)"; fi
  done
}

echo "== Installing packages"
if [ "$SUDO" = "unavailable" ]; then
  echo "Not root and no sudo: skipping package installs."
elif command -v apt-get >/dev/null 2>&1; then
  $SUDO apt-get update -qq
  install_pkgs "env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq" $PKGS_APT
elif command -v dnf >/dev/null 2>&1; then
  install_pkgs "dnf install -y -q" $PKGS_RPM
elif command -v yum >/dev/null 2>&1; then
  install_pkgs "yum install -y -q" $PKGS_RPM
else
  echo "No apt-get, dnf or yum found: skipping package installs."
fi

# Debian and Ubuntu install fd as fdfind and bat as batcat.
mkdir -p "$HOME/.local/bin"
link_alias() {
  if ! command -v "$1" >/dev/null 2>&1 && command -v "$2" >/dev/null 2>&1; then
    ln -sf "$(command -v "$2")" "$HOME/.local/bin/$1" && echo "linked $1 -> $2"
  fi
}
link_alias fd fdfind
link_alias bat batcat

if [ "$want_duckdb" -eq 1 ] && ! command -v duckdb >/dev/null 2>&1; then
  echo "== Installing duckdb"
  if curl -fsSL https://install.duckdb.org | sh; then
    found="$(find "$HOME/.duckdb" -type f -name duckdb -perm -u+x 2>/dev/null | head -1)"
    [ -n "$found" ] && ln -sf "$found" "$HOME/.local/bin/duckdb" && echo "linked duckdb -> $found"
  else
    echo "duckdb install failed (no internet?)"
  fi
fi

if ! grep -qs 'HOME/.local/bin' "$HOME/.bashrc"; then
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
  echo "added ~/.local/bin to PATH in ~/.bashrc"
fi

if [ ! -e "$HOME/.tmux.conf" ]; then
  printf 'set -g mouse on\nset -g history-limit 50000\n' > "$HOME/.tmux.conf"
  echo "wrote ~/.tmux.conf (mouse scrolling, long history)"
fi

echo
echo "== Environment"
( . /etc/os-release 2>/dev/null && echo "OS: ${PRETTY_NAME:-unknown}" ) || echo "OS: $(uname -sr)"
for t in claude git python3 node docker tmux rg fd bat jq sqlite3 mlr duckdb cloc http tree htop; do
  if ! command -v "$t" >/dev/null 2>&1; then
    printf '  %-8s missing\n' "$t"
  elif [ "$t" = tmux ]; then
    printf '  %-8s %s\n' "$t" "$(tmux -V 2>&1)"
  else
    printf '  %-8s %s\n' "$t" "$("$t" --version 2>&1 | head -1)"
  fi
done

echo
echo "Next:"
echo "  bash ~/cc-kit/install.sh      # Claude Code config"
echo "  tmux new -s work                    # reattach after a drop: tmux attach -t work"
