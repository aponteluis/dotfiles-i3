#!/usr/bin/env bash

if [[ "${1:-}" == "--toggle" ]]; then
  dunstctl set-paused toggle 2>/dev/null
  sleep 0.05
  pkill -USR1 -f "polybar/scripts/dnd.sh --watch" 2>/dev/null || true
  exit 0
fi

# Kill duplicate watcher instances on Polybar reload
for pid in $(pgrep -f "polybar/scripts/dnd.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

print_status() {
  if pgrep -x dunst >/dev/null && dunstctl is-paused 2>/dev/null | grep -q "true"; then
    echo "%{F#555555}󰂛%{F-}"
  else
    echo "󰂚"
  fi
}

trap ':' USR1
while true; do
  print_status
  sleep 5 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
