#!/bin/bash
# Remove the download agent and its makepkg config. Does NOT uninstall Resolve
# (use: sudo pacman -Rns davinci-resolve-studio).
set -euo pipefail
rm -fv "$HOME/.local/bin/blackmagic-dlagent"
conf=${XDG_CONFIG_HOME:-$HOME/.config}/pacman/makepkg.conf
if [[ -f $conf ]]; then
  sed -i '/davinci-resolve-arch/d;/blackmagic-dlagent/d;/^# Replaces only makepkg/d' "$conf"
  [[ -s $conf ]] || rm -fv "$conf"
fi
echo "Agent removed. The two licence fixes are left in place (harmless)."
