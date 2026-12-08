#!/bin/bash
pidfile="${XDG_RUNTIME_DIR:-/tmp}/niri-power-menu.pid"
conf="$HOME/.config/niri/power-menu.ini"
close_menu() {
    if [ -f "$pidfile" ]; then
        pid=$(cat "$pidfile" 2>/dev/null || true)
        if [ -n "$pid" ]; then
            pkill -P "$pid" 2>/dev/null || true
            kill "$pid" 2>/dev/null || true
        fi
        rm -f "$pidfile"
    fi
    pkill -x fuzzel 2>/dev/null || true
}
if [ -f "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null; then
    close_menu
    exit 0
fi
echo $$ > "$pidfile"
trap 'rm -f "$pidfile"' EXIT
choice=$(printf '%s\n' "Power off" "Reboot" "Sleep" "Logout" "Restart niri" | fuzzel --dmenu --config="$conf") || exit 0
case "$choice" in
    "Power off") systemctl poweroff ;;
    "Reboot") systemctl reboot ;;
    "Sleep") systemctl suspend ;;
    "Logout") niri msg action quit ;;
    "Restart niri")
        if systemctl --user cat niri.service >/dev/null 2>&1; then
            systemctl --user restart niri.service
        else
            niri msg action load-config-file
        fi
        ;;
esac
