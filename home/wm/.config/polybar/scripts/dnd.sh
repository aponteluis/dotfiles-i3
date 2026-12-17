#!/usr/bin/env bash

SELF_MATCH="polybar/scripts/dnd.sh --watch"

if [[ "${1:-}" == "--toggle" ]]; then
  dunstctl set-paused toggle 2>/dev/null
  sleep 0.05
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

print_status() {
  if pgrep -x dunst >/dev/null && dunstctl is-paused 2>/dev/null | grep -q "true"; then
    echo "%{F#f2cc78}󰂛%{F-}"
  else
    echo "󰂚"
  fi
}

sleep_pid=""
trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' TERM INT
trap ':' USR1

while true; do
  print_status
  sleep infinity &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
