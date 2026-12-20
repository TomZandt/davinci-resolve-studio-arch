#!/bin/bash
# Install DaVinci Resolve Studio on Arch-based distros (tested on Omarchy).
#
#   ./install.sh [--dry-run]
#
# What it does:
#   1. installs the Blackmagic download agent + a makepkg config that uses it
#   2. makes sure an OpenCL driver is present (NVIDIA: installs opencl-nvidia)
#   3. builds and installs the davinci-resolve-studio AUR package
#   4. applies the two fixes Resolve's licence check needs on Arch
# Safe to re-run. Nothing is touched outside ~/.local/bin, your makepkg config
# (~/.config/pacman, or $XDG_CONFIG_HOME/pacman), the packages themselves, and
# the two licence paths in step 4. It uses sudo for pacman (opencl-nvidia),
# mkdir/ln for the CA path, and chown on /opt/resolve/.license.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DRY=0
for arg in "$@"; do
  case $arg in
    --dry-run) DRY=1 ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
run() { if ((DRY)); then printf '[dry-run] %s\n' "$*"; else "$@"; fi; }

[[ $EUID -ne 0 ]] || { echo "Run as your normal user, not root (sudo is used where needed)." >&2; exit 1; }
command -v pacman >/dev/null || { echo "This installer is for Arch-based systems (pacman not found)." >&2; exit 1; }
if command -v yay >/dev/null; then helper=yay
elif command -v paru >/dev/null; then helper=paru
else echo "Install an AUR helper first (yay or paru)." >&2; exit 1; fi

# The download agent runs before makepkg has installed any dependencies, so
# these must already be on the system (plain Arch installs often lack python).
missing=()
for tool in curl python3 makepkg; do command -v "$tool" >/dev/null || missing+=("$tool"); done
if ((${#missing[@]})); then
  echo "Missing: ${missing[*]}. Install them first: sudo pacman -S --needed base-devel curl python" >&2
  exit 1
fi

# Another Resolve already installed? Don't fight it.
for pkg in davinci-resolve davinci-resolve-beta davinci-resolve-studio-beta davinci-resolve-studio-aacfix; do
  if pacman -Qq "$pkg" &>/dev/null; then
    echo "$pkg is installed and conflicts with davinci-resolve-studio. Remove it first if you want the standard package." >&2
    exit 1
  fi
done

say "1/4  Download agent"
run install -Dm755 "$here/scripts/blackmagic-dlagent" "$HOME/.local/bin/blackmagic-dlagent"
conf=${XDG_CONFIG_HOME:-$HOME/.config}/pacman/makepkg.conf
if [[ -f $conf ]] && grep -Eq '^# davinci-resolve(-studio)?-arch:' "$conf"; then
  echo "makepkg config already set up: $conf"
else
  run mkdir -p "$(dirname "$conf")"
  if ((DRY)); then echo "[dry-run] append config/makepkg.conf to $conf"; else { echo; cat "$here/config/makepkg.conf"; } >>"$conf"; fi
fi

say "2/4  OpenCL driver"
command -v lspci >/dev/null || echo "lspci not found (install pciutils): skipping GPU detection."
gpus=$(lspci 2>/dev/null | grep -iE 'vga|3d|display' || true)
if grep -qi nvidia <<<"$gpus"; then
  if pacman -Qq opencl-nvidia &>/dev/null; then
    echo "opencl-nvidia already installed"
  else
    run sudo pacman -S --needed opencl-nvidia
  fi
elif grep -qiE '\bamd\b|\bati\b|advanced micro' <<<"$gpus"; then
  echo "AMD GPU: install an OpenCL runtime yourself (e.g. rocm-opencl-runtime) if pacman asks for 'opencl-driver'."
else
  echo "No NVIDIA/AMD GPU detected. Resolve needs a supported GPU; pacman may ask you to pick an 'opencl-driver'."
fi

say "3/4  DaVinci Resolve Studio (AUR build, the zip is fetched automatically)"
run "$helper" -S --needed davinci-resolve-studio

say "4/4  Licence fixes"
ca=/etc/pki/tls/certs/ca-bundle.crt
if [[ -e $ca || -L $ca ]]; then echo "CA bundle path present: $ca"
else run sudo mkdir -p "$(dirname "$ca")"; run sudo ln -s /etc/ssl/certs/ca-certificates.crt "$ca"; fi
lic=/opt/resolve/.license
if [[ -d $lic && $(stat -c %U "$lic") == "$(id -un)" ]] ; then echo "$lic already owned by $(id -un)"
elif [[ -d $lic ]]; then run sudo chown "$(id -un):$(id -gn)" "$lic"
elif ((DRY)); then echo "[dry-run] $lic does not exist yet; after the install, chown it to $(id -un)"
else echo "$lic not found (is Resolve installed?)" >&2; fi

say "Done. Start DaVinci Resolve from your app launcher and enter your Studio licence."
