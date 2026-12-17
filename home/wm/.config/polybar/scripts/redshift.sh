#!/usr/bin/env bash

STATE_FILE="/tmp/night-mode"
SELF_MATCH="polybar/scripts/redshift.sh --watch"

notify_watcher() {
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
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
    [[ -f "$STATE_FILE" ]] && set_day || set_night
    exit 0
    ;;
  --day)   set_day; exit 0 ;;
  --night) set_night; exit 0 ;;
esac

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

print_status() {
  [[ -f "$STATE_FILE" ]] && echo "%{F#f2cc78}󰖔%{F-}" || echo "%{F#dce0e6}󰖨%{F-}"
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
