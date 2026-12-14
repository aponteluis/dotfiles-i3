#!/usr/bin/env bash

case "${1:-}" in
  up)       wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
  down)     wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
  mute)     wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  mic|mic-mute)
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
    polybar-msg action "#mic.exec" >/dev/null 2>&1 || true
    if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -q "\[MUTED\]"; then
      dunstify -a "OSD" -u normal -t 1100 -h string:x-dunst-stack-tag:mic "󰍭  Mic muted"
    else
      dunstify -a "OSD" -u normal -t 1100 -h string:x-dunst-stack-tag:mic "󰍬  Mic active"
    fi
    exit 0
    ;;
esac

info=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)
vol=$(awk '{printf "%d", $2 * 100}' <<< "$info")

if grep -q "\[MUTED\]" <<< "$info"; then
  dunstify -a "OSD" -u normal -t 1100 -h string:x-dunst-stack-tag:vol -h int:value:0 "󰝟  Muted"
else
  dunstify -a "OSD" -u normal -t 1100 -h string:x-dunst-stack-tag:vol -h int:value:"$vol" "󰕾  Volume: ${vol}%"
fi
