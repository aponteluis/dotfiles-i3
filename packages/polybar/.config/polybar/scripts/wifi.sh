#!/usr/bin/env bash

SELF_MATCH="polybar/scripts/wifi.sh --watch"
wdir=(/sys/class/net/*/wireless)
[[ -e "${wdir[0]}" ]] || exit 0
IFACE=$(basename "$(dirname "${wdir[0]}")")

notify_watcher() {
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
}

if [[ "${1:-}" == "--toggle" ]]; then
  if iwctl device "$IFACE" show 2>/dev/null | grep -q "Powered.*on"; then
    iwctl device "$IFACE" set-property Powered off >/dev/null 2>&1
  else
    rfkill unblock wifi >/dev/null 2>&1
    iwctl device "$IFACE" set-property Powered on >/dev/null 2>&1
  fi
  sleep 0.25
  notify_watcher
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

print_status() {
  if [[ "$(cat "/sys/class/net/$IFACE/operstate" 2>/dev/null)" == "up" ]]; then
    echo "%{F#a3c8e8}󰖩%{F-}"
  elif iwctl device "$IFACE" show 2>/dev/null | grep -q "Powered.*on"; then
    echo "%{F#cccccc}󰖩%{F-}"
  else
    echo "%{F#555555}󰖪%{F-}"
  fi
}

sleep_pid=""
trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' TERM INT
trap ':' USR1

while true; do
  print_status
  sleep 5 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
