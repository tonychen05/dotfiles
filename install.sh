#!/usr/bin/env bash
# Stow-based dotfiles installer.
# Usage: ./install.sh                 - stow everything
#        ./install.sh nvim tmux zsh   - stow only the named packages

set -euo pipefail
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

PACKAGES=(bin git lazygit zsh vim gtk fastfetch fcitx5 ghostty gtk-3.0 gtk-4.0 hypr kitty mako nvim pi quickshell rofi sqlfluff starship swaync tmux uwsm wal wallpapers waybar yazi)

command -v stow >/dev/null || { echo "install.sh: GNU Stow is required but not found on PATH." >&2; exit 1; }

selected=("$@")
if [ ${#selected[@]} -eq 0 ]; then
  selected=("${PACKAGES[@]}")
fi

for pkg in "${selected[@]}"; do
  found=0
  for known in "${PACKAGES[@]}"; do
    [ "$known" = "$pkg" ] && found=1 && break
  done
  if [ "$found" -eq 0 ]; then
    echo "install.sh: unknown package '$pkg'" >&2
    exit 1
  fi
done

mkdir -p "$HOME/.config"

echo "Stowing: ${selected[*]}"
stow -d "$DOTFILES_DIR" -t "$HOME" "${selected[@]}"

echo "Done."
