#!/usr/bin/env bash

SELF_MATCH="polybar/scripts/mic.sh --watch"

if [[ "${1:-}" == "--toggle" ]]; then
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle >/dev/null 2>&1
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done
pkill -f "^pactl subscribe$" 2>/dev/null || true

is_mic_active() {
  pactl list source-outputs 2>/dev/null | awk '
    /^Source Output #/ { if (in_blk && !ignore) found=1; in_blk=1; ignore=0 }
    /media\.name = "Peak detect"/ || /application\.process\.binary = "(pulsemixer|pavucontrol)"/ { ignore=1 }
    END { if (in_blk && !ignore) found=1; exit !found }
  '
}

last_out="__init__"
print_status() {
  local out=""
  if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -Fq "[MUTED]"; then
    out=" %{F#ff7b7b}󰍭%{F-}"
  elif is_mic_active; then
    out=" %{F#a8e0a8}󰍬%{F-}"
  fi
  if [[ "$out" != "$last_out" ]]; then
    echo "$out"
    last_out="$out"
  fi
}

trap '' USR1
coproc PACTL { exec pactl subscribe 2>/dev/null; }
trap 'kill "$PACTL_PID" 2>/dev/null || true; exit 0' TERM INT EXIT

print_status
while IFS= read -r -u "${PACTL[0]}" line; do
  case "$line" in
    *" on source "*|*" on source-output "*) print_status ;;
  esac
done
