#!/usr/bin/env bash
set -euo pipefail

# Matugen expands ~ in output paths, but not XDG environment variables.
scheme_dir="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"

# Pinned to Tokyo Night to match nvim/kitty. Delete tokyonight-scheme.json
# (or rename it) to let caelestia follow the wallpaper via Matugen again.
pinned="$HOME/.config/caelestia/tokyonight-scheme.json"
if [[ -f "$pinned" ]]; then
  install -Dm644 "$pinned" "$scheme_dir/scheme.json"
else
  install -Dm644 "$HOME/.cache/matugen/caelestia.json" "$scheme_dir/scheme.json"
fi
