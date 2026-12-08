#!/bin/bash
export PATH="/usr/bin:/bin:$PATH"
cmd=$1
sink="@DEFAULT_AUDIO_SINK@"
case "$cmd" in
    up)
        wpctl set-volume -l 1.0 "$sink" 5%+
        notify-send -t 800 -h string:x-canonical-private-synchronous:vol "Volume" "$(wpctl get-volume "$sink")"
        ;;
    down)
        wpctl set-volume "$sink" 5%-
        notify-send -t 800 -h string:x-canonical-private-synchronous:vol "Volume" "$(wpctl get-volume "$sink")"
        ;;
    mute)
        wpctl set-mute "$sink" toggle
        notify-send -t 800 -h string:x-canonical-private-synchronous:vol "Volume" "$(wpctl get-volume "$sink")"
        ;;
    bright-up)
        brightnessctl set 5%+
        notify-send -t 800 -h string:x-canonical-private-synchronous:bri "Brightness" "$(brightnessctl get) "
        ;;
    bright-down)
        brightnessctl set 5%-
        notify-send -t 800 -h string:x-canonical-private-synchronous:bri "Brightness" "$(brightnessctl get) "
        ;;
esac
