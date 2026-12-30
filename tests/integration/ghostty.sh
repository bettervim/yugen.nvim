#!/usr/bin/env bash
# Exercise name lookup and the resolved configuration without using the desktop config.
set -euo pipefail
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache"
dir="$XDG_CONFIG_HOME/ghostty"
mkdir -p "$dir/themes"
for mode in Dark Light; do
  name="Yugen $mode"
  cp "ports/ghostty/$name" "$dir/themes/"
  printf 'theme = %s\n' "$name" > "$dir/config"
  ghostty +validate-config
  ghostty +show-config > "$tmp/resolved"
  while IFS= read -r line; do
    [[ -z "$line" || "$line" == '#'* ]] && continue
    grep -Fqix -- "$line" "$tmp/resolved" || { echo "Missing option: $line" >&2; exit 1; }
  done < "$dir/themes/$name"
  echo "PASS Ghostty $name"
done
