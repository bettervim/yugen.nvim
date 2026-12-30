#!/usr/bin/env bash
# Reproducible archives with the contents of each theme directory at the root.
set -euo pipefail
cd "$(dirname "$0")/.."
python3 scripts/validate.py
mkdir -p dist
archive() {
  local port=$1
  shift
  tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner --mode='u=rwX,go=rX' \
    -C "ports/$port" -cf - "$@" | gzip -n > "dist/yugen-$port.tar.gz"
}
archive ghostty 'Yugen Dark' 'Yugen Light'
archive rex-rune yugen-dark.toml yugen-light.toml
archive omarchy yugen-{dark,light}/{colors.toml,preview.png,backgrounds/still-water.png}
cd dist
sha256sum yugen-{ghostty,rex-rune,omarchy}.tar.gz > SHA256SUMS
