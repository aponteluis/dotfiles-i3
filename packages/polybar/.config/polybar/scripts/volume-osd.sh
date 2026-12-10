#!/usr/bin/env bash

case "${1:-}" in
  up)   wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+ ;;
  down) wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
  mute) wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  mic)
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
    polybar-msg action "#mic.exec" >/dev/null 2>&1 || true
    if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q "\[MUTED\]"; then
      dunstify -a "OSD" -u normal -t 1500 -h string:x-dunst-stack-tag:osd "󰍭  Microphone muted"
    else
      dunstify -a "OSD" -u normal -t 1500 -h string:x-dunst-stack-tag:osd "󰍬  Microphone active"
    fi
    exit 0
    ;;
esac

info=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
vol=$(awk '{printf "%d", $2 * 100}' <<< "$info")

if grep -q "\[MUTED\]" <<< "$info"; then
  dunstify -a "OSD" -u normal -t 1500 -h string:x-dunst-stack-tag:osd -h int:value:0 "󰝟  Audio muted"
else
  if (( vol < 35 )); then icon="󰕿"
  elif (( vol < 70 )); then icon="󰖀"
  else icon="󰕾"
  fi
  dunstify -a "OSD" -u normal -t 1500 -h string:x-dunst-stack-tag:osd -h int:value:"$vol" "${icon}  Volume: ${vol}%"
fi
