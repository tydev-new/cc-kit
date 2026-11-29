#!/usr/bin/env bash
# One setup command after the kit is on the VM.
# Installs nano and tmux if they are missing, configures tmux mouse copy over SSH,
# then runs install.sh. Does not start Claude.
# Safe to re-run. Package installs use sudo only when this user is not root.
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)"

as_root() {
  if [ "$(id -u)" -eq 0 ]; then
    "$@"
  else
    sudo "$@"
  fi
}

can_install_packages() {
  if [ "$(id -u)" -eq 0 ]; then
    return 0
  fi
  if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    return 0
  fi
  return 1
}

install_packages() {
  local pkgs=("$@")
  [ "${#pkgs[@]}" -eq 0 ] && return 0
  if ! can_install_packages; then
    echo "Not root and no passwordless sudo. Install by hand: ${pkgs[*]}" >&2
    return 1
  fi
  if command -v apt-get >/dev/null 2>&1; then
    as_root env DEBIAN_FRONTEND=noninteractive apt-get update -qq
    as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${pkgs[@]}"
  elif command -v dnf >/dev/null 2>&1; then
    as_root dnf install -y -q "${pkgs[@]}"
  elif command -v yum >/dev/null 2>&1; then
    as_root yum install -y -q "${pkgs[@]}"
  elif command -v apk >/dev/null 2>&1; then
    as_root apk add --no-cache "${pkgs[@]}"
  else
    echo "No apt-get, dnf, yum, or apk found. Install by hand: ${pkgs[*]}" >&2
    return 1
  fi
}

# --- tmux-clipboard start ---
configure_tmux_clipboard() {
  local f="$HOME/.tmux.conf"
  local begin="# BEGIN cc-kit tmux"
  local end="# END cc-kit tmux"
  local need_mouse=1 need_clip=1 block

  if [ -f "$f" ] && grep -qF "$begin" "$f"; then
    echo "unchanged  $f (cc-kit block already present)"
    return 0
  fi
  if [ -f "$f" ]; then
    if grep -Eq '^[[:space:]]*set[[:space:]]+-g[[:space:]]+mouse[[:space:]]+on[[:space:]]*(#.*)?$' "$f"; then
      need_mouse=0
    fi
    if grep -Eq '^[[:space:]]*set[[:space:]]+-s[[:space:]]+set-clipboard[[:space:]]+on[[:space:]]*(#.*)?$' "$f"; then
      need_clip=0
    fi
    if [ "$need_mouse" -eq 0 ] && [ "$need_clip" -eq 0 ]; then
      echo "unchanged  $f (mouse and set-clipboard already set)"
      return 0
    fi
  fi

  if [ ! -e "$f" ]; then
    cat > "$f" <<'EOF'
# cc-kit: mouse select and OSC 52 clipboard for a remote SSH session with no display.
# If the terminal blocks OSC 52, hold Shift and drag to use the local terminal's selection.
set -g mouse on
set -s set-clipboard on
set -g history-limit 50000
EOF
    echo "wrote      $f"
    return 0
  fi

  block="$begin"$'\n'
  if [ "$need_mouse" -eq 1 ]; then
    block+="set -g mouse on"$'\n'
  fi
  if [ "$need_clip" -eq 1 ]; then
    block+="set -s set-clipboard on"$'\n'
  fi
  block+="$end"$'\n'
  if [ -s "$f" ] && [ "$(tail -c 1 "$f" | wc -l)" -eq 0 ]; then
    printf '\n' >> "$f"
  fi
  printf '\n%s' "$block" >> "$f"
  echo "updated    $f"
}
# --- tmux-clipboard end ---

echo "== nano and tmux"
need=()
command -v nano >/dev/null 2>&1 || need+=(nano)
command -v tmux >/dev/null 2>&1 || need+=(tmux)
if [ "${#need[@]}" -gt 0 ]; then
  echo "missing   ${need[*]}; installing"
  install_packages "${need[@]}"
fi
for cmd in nano tmux; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "present   $cmd ($(command -v "$cmd"))"
  else
    echo "FAILED    $cmd is still not on PATH" >&2
    exit 1
  fi
done

optional=()
command -v rg >/dev/null 2>&1 || optional+=(ripgrep)
command -v jq >/dev/null 2>&1 || optional+=(jq)
if [ "${#optional[@]}" -gt 0 ]; then
  echo "== optional: ${optional[*]}"
  if install_packages "${optional[@]}"; then
    echo "optional packages requested"
  else
    echo "optional packages were not installed; continuing"
  fi
fi

echo "== tmux clipboard"
configure_tmux_clipboard

echo "== Claude config"
bash "$src/install.sh"
