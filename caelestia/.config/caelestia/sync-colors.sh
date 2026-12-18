#!/usr/bin/env bash
set -euo pipefail

# Matugen expands ~ in output paths, but not XDG environment variables.
scheme_dir="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"

# Follows the wallpaper via Matugen. To pin Tokyo Night again, rename
# tokyonight-scheme.json.off back to tokyonight-scheme.json.
pinned="$HOME/.config/caelestia/tokyonight-scheme.json"
if [[ -f "$pinned" ]]; then
  install -Dm644 "$pinned" "$scheme_dir/scheme.json"
else
  install -Dm644 "$HOME/.cache/matugen/caelestia.json" "$scheme_dir/scheme.json"
fi
