#!/usr/bin/env sh
set -eu

img=${1:-}
[ -n "$img" ] || { echo "Usage: set.sh <image>" >&2; exit 1; }
[ -f "$img" ] || { echo "Image not found: $img" >&2; exit 1; }

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

matugen image "$img" \
    -c "$dir/matugen/config.toml" \
    -m dark \
    -t scheme-content \
    --source-color-index 0 \
    -q
