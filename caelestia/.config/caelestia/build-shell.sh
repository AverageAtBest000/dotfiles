#!/usr/bin/env bash
# Builds ~/.config/quickshell/caelestia: the packaged caelestia shell with the
# files in shell-overrides/ swapped in. Quickshell prefers ~/.config over
# /etc/xdg, so `qs -c caelestia` then runs this copy.
#
# Runs at Hyprland start, so caelestia-shell updates are picked up on the next
# login. If an update changed a file we override (its sha256 no longer matches
# shell-overrides.sha256), the copy is removed and the stock shell runs instead.
# Re-check the override against the new upstream file, then refresh the hash:
#   (cd /etc/xdg/quickshell/caelestia && sha256sum <path>) > ~/.config/caelestia/shell-overrides.sha256
set -euo pipefail

src=/etc/xdg/quickshell/caelestia
here="$HOME/.config/caelestia"
overrides="$here/shell-overrides"
dest="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia"
marker=".built-by-dotfiles"

# Never delete a hand-made config that this script didn't create.
if [[ -e $dest && ! -e $dest/$marker ]]; then
  echo "build-shell: $dest exists and wasn't built here; leaving it alone" >&2
  exit 0
fi

use_stock() {
  echo "build-shell: $1; using the stock caelestia shell" >&2
  command -v notify-send >/dev/null && notify-send "Caelestia overrides disabled" "$1" || true
  rm -rf "$dest"
  exit 0
}

[[ -f $src/shell.qml ]] || use_stock "caelestia-shell is not installed"
(cd "$src" && sha256sum --quiet --check "$here/shell-overrides.sha256" >/dev/null 2>&1) \
  || use_stock "caelestia-shell changed a file in shell-overrides/"

tmp=$(mktemp -d "$dest.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
cp -a "$src/." "$tmp/"
cp -a "$overrides/." "$tmp/"
touch "$tmp/$marker"
rm -rf "$dest"
mv "$tmp" "$dest"
trap - EXIT
