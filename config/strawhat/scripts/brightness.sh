#!/usr/bin/env bash
set -euo pipefail

device="intel_backlight"
step="${2:-5}"

case "${1:-}" in
    up)   brightnessctl -q -d "$device" set "${step}%+" ;;
    down) brightnessctl -q -d "$device" set "${step}%-" ;;
    *)    echo "usage: $0 up|down [percent]" >&2; exit 2 ;;
esac
