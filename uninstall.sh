#!/bin/bash
# Remove the download agent and its makepkg config. Does NOT uninstall Resolve
# (use: sudo pacman -Rns davinci-resolve-studio).
set -euo pipefail
rm -fv "$HOME/.local/bin/blackmagic-dlagent"
conf=${XDG_CONFIG_HOME:-$HOME/.config}/pacman/makepkg.conf
if [[ -f $conf ]]; then
  # Delete only a complete block. With either marker missing (hand-edited
  # config), a range delete would run to the end of the file, so stop instead.
  if grep -q '^# davinci-resolve-arch:' "$conf" && grep -q '^unset _dlagents _agent$' "$conf"; then
    cp -a "$conf" "$conf.bak"
    sed -i '/^# davinci-resolve-arch:/,/^unset _dlagents _agent$/d' "$conf"
    echo "Removed the block from $conf (backup: $conf.bak)"
  else
    echo "Couldn't find the whole davinci-resolve-arch block in $conf; left it untouched. Remove the DLAGENTS lines by hand." >&2
  fi
  [[ -s $conf ]] || rm -fv "$conf"
fi
echo "Agent removed. The two licence fixes are left in place (harmless)."
