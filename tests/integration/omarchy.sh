#!/usr/bin/env bash
# Omarchy 4.0.3 supports headless staging. Never run the desktop hooks.
set -euo pipefail
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/home" XDG_RUNTIME_DIR="$tmp/run" XDG_CONFIG_HOME="$tmp/home/.config"
export XDG_STATE_HOME="$tmp/home/.local/state" OMARCHY_PATH=/usr/share/omarchy
export OMARCHY_THEME_HEADLESS=1 OMARCHY_THEME_SKIP_BACKGROUND=1
export PATH="$OMARCHY_PATH/bin:/usr/bin:/bin"
grep -q 'OMARCHY_THEME_HEADLESS' "$OMARCHY_PATH/bin/omarchy-theme-set"
themes="$XDG_CONFIG_HOME/omarchy/themes"
current="$XDG_STATE_HOME/omarchy/current"
mkdir -p "$themes" "$XDG_RUNTIME_DIR"
if [[ $# == 1 ]]; then
  tar -xzf "$1" -C "$themes"
else
  cp -R ports/omarchy/yugen-{dark,light} "$themes/"
fi
for mode in dark light; do
  name=yugen-$mode
  omarchy-theme-set "$name"
  test "$(cat "$current/theme.name")" = "$name"
  cmp "ports/omarchy/$name/colors.toml" "$current/theme/colors.toml"
  grep -q "mode = \"$mode\"" "$current/theme/colors.toml"
  grep -q 'bjarneo/aether.nvim' "$current/theme/neovim.lua"
  for output in ghostty.conf shell.toml hyprland.lua neovim.lua; do
    test -s "$current/theme/$output"
    if grep -q '{{' "$current/theme/$output"; then echo "Unresolved template: $output" >&2; exit 1; fi
  done
  test "$(grep -c '^palette = ' "$current/theme/ghostty.conf")" = 16
  python3 - "$current/theme" <<'PY'
import sys
import tomllib
from pathlib import Path
theme = Path(sys.argv[1])
colors = tomllib.loads((theme / "colors.toml").read_text())
keys = ("background red green yellow blue magenta cyan foreground muted bright_red "
        "bright_green bright_yellow bright_blue bright_magenta bright_cyan bright_foreground")
lines = (theme / "ghostty.conf").read_text().lower().splitlines()
for i, key in enumerate(keys.split()):
    if f"palette = {i}={colors[key].lower()}" not in lines:
        raise SystemExit(f"Wrong ANSI slot {i} ({key})")
PY
  test -s "$current/theme/backgrounds/still-water.png"
  test -s "$current/theme/preview.png"
  grep -Fxi "$(grep '^background = ' "ports/ghostty/Yugen ${mode^}")" "$current/theme/ghostty.conf"
  echo "PASS Omarchy $name"
done
