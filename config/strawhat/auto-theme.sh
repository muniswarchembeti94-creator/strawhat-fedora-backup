#!/bin/bash
conf="$HOME/.config/strawhat"
while true; do
    bash "$conf/auto-theme-once.sh" || true
    if command -v inotifywait >/dev/null 2>&1; then
        inotifywait -q -t 10 -e close_write,moved_to,attrib \
            "$HOME/.config/gtk-4.0" \
            "$HOME/.config/gtk-3.0" \
            "$HOME/Pictures" \
            >/dev/null 2>&1 || true
    else
        sleep 8
    fi
done
