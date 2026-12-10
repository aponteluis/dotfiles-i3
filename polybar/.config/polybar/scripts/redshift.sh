#!/usr/bin/env bash

STATE_FILE="/tmp/night-mode"

notify_watcher() {
  pkill -USR1 -f "polybar/scripts/redshift.sh --watch" 2>/dev/null || true
}

set_day() {
  rm -f "$STATE_FILE"
  notify_watcher
  redshift -m randr -x >/dev/null 2>&1 &
}

set_night() {
  touch "$STATE_FILE"
  notify_watcher
  redshift -m randr -P -O 4200 >/dev/null 2>&1 &
}

case "${1:-}" in
  --toggle)
    if [[ -f "$STATE_FILE" ]]; then
      set_day
    else
      set_night
    fi
    exit 0
    ;;
  --day)
    set_day
    exit 0
    ;;
  --night)
    set_night
    exit 0
    ;;
esac

# Kill duplicate watcher instances on Polybar reload
for pid in $(pgrep -f "polybar/scripts/redshift.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

print_status() {
  if [[ -f "$STATE_FILE" ]]; then
    echo "%{F#d0a85c}󰖔%{F-}"
  else
    echo "%{F#555555}󰖨%{F-}"
  fi
}

trap ':' USR1
while true; do
  print_status
  sleep 60 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
