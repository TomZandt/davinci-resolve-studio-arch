#!/bin/bash
# Remove the download agent and its block in your makepkg config. Does NOT
# uninstall Resolve (use: sudo pacman -Rns davinci-resolve-studio).
# Like makepkg, it reads $XDG_CONFIG_HOME/pacman/makepkg.conf if that is set,
# otherwise ~/.config/pacman/makepkg.conf; the path it uses is printed first.
# A timestamped backup of the config is kept every time it changes it.
set -euo pipefail

conf=${XDG_CONFIG_HOME:-$HOME/.config}/pacman/makepkg.conf
start_re='^# davinci-resolve(-studio)?-arch:'
end_re='^unset (_bmd_agent )?_dlagents _agent$'

echo "makepkg config: $conf"
block_gone=1
if [[ -f $conf ]]; then
  if grep -Eq "$start_re" "$conf"; then
    # Only remove a complete block. With the end marker missing (hand-edited
    # config), a range delete would run to the end of the file, so stop instead.
    if grep -Eq "$end_re" "$conf"; then
      backup="$conf.bak.$(date +%Y%m%d-%H%M%S)"
      cp -a "$conf" "$backup"
      # Drop the block and the blank line install.sh put in front of it.
      awk -v start="$start_re" -v end="$end_re" '
        $0 ~ start { skip = 1; held = 0; next }
        skip { if ($0 ~ end) skip = 0; next }
        { if (held) print ""; if ($0 == "") { held = 1; next } held = 0; print }
      ' "$backup" >"$conf"
      echo "Removed the block. Backup: $backup"
    else
      block_gone=0
      echo "Found the start of the block but not its end in $conf; left it untouched. Remove the DLAGENTS lines by hand." >&2
    fi
  else
    echo "No davinci-resolve-studio-arch block in $conf."
  fi
else
  echo "No makepkg config there."
fi

if ((block_gone)); then
  rm -fv "$HOME/.local/bin/blackmagic-dlagent"
  echo "Agent removed. The two licence fixes are left in place (harmless)."
else
  echo "Agent kept, because the config block still refers to it."
fi
