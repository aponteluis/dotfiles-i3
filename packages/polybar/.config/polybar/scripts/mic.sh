#!/usr/bin/env bash

SELF_MATCH="polybar/scripts/mic.sh --watch"

notify_watcher() {
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
}

if [[ "${1:-}" == "--toggle" ]]; then
  wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle >/dev/null 2>&1
  notify_watcher
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

is_mic_active() {
  pactl list source-outputs 2>/dev/null | awk '
    /^Source Output #/ { if (in_blk && !ignore) found=1; in_blk=1; ignore=0 }
    /media\.name = "Peak detect"/ || /application\.process\.binary = "(pulsemixer|pavucontrol)"/ { ignore=1 }
    END { if (in_blk && !ignore) found=1; exit !found }
  '
}

print_status() {
  if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ 2>/dev/null | grep -Fq "[MUTED]"; then
    echo "%{F#cc6666}󰍭%{F-} "
  elif is_mic_active; then
    echo "%{F#8fbc8f}󰍬%{F-} "
  else
    echo ""
  fi
}

sleep_pid=""
trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' TERM INT
trap ':' USR1

while true; do
  print_status
  sleep 2 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
