#!/usr/bin/env bash
# Straw Hat power menu (Rofi), bound to Super+X. Press Super+X again to close it.
set -u

THEME="$HOME/.config/rofi/strawhat-power.rasi"
ROFI_CONFIG="$HOME/.config/rofi/config.rasi"

CONFIRM=false     # true = ask before power off, restart and logout

# toggle: if any rofi window is open, close it
if pgrep -x rofi >/dev/null; then
    pkill -x rofi
    exit 0
fi

choice="$(printf 'Power Off\nRestart\nLock\nLogout\nSleep\nCancel' | rofi -dmenu -format i -no-custom \
    -theme "$THEME" -mesg "ESC · CLOSE" -p "")" || exit 0

confirm() {
    [ "$CONFIRM" = true ] || return 0
    answer="$(printf 'Yes, %s\nCancel' "$1" | rofi -dmenu -no-custom -p "Sure?" \
        -config "$ROFI_CONFIG" -theme "$HOME/.config/rofi/strawhat-launcher.rasi" \
        -theme-str 'window { width: 420px; } listview { lines: 2; }')" || return 1
    [ "$answer" = "Yes, $1" ]
}

lock_screen() {
    if command -v swaylock >/dev/null; then exec swaylock -f
    elif command -v gtklock >/dev/null; then exec gtklock
    elif command -v hyprlock >/dev/null; then exec hyprlock
    else
        exec rofi -config "$ROFI_CONFIG" -e "No screen locker is installed. A small one in the Fedora repos is swaylock."
    fi
}

case "$choice" in
    0) confirm "power off" && exec systemctl poweroff ;;
    1) confirm "restart"   && exec systemctl reboot ;;
    2) lock_screen ;;
    3) confirm "log out"   && { niri msg action quit --skip-confirmation || niri msg action quit; } ;;
    4) exec systemctl suspend ;;
    *) exit 0 ;;
esac
