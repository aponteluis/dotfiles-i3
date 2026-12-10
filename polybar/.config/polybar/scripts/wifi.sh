#!/usr/bin/env bash

wdir=(/sys/class/net/*/wireless)
[[ -e "${wdir[0]}" ]] || exit 0
IFACE=$(basename "$(dirname "${wdir[0]}")")

if [[ "${1:-}" == "--toggle" ]]; then
  if iwctl device "$IFACE" show 2>/dev/null | grep -q "Powered.*on"; then
    iwctl device "$IFACE" set-property Powered off >/dev/null 2>&1
  else
    rfkill unblock wifi >/dev/null 2>&1
    iwctl device "$IFACE" set-property Powered on >/dev/null 2>&1
  fi
  sleep 0.3
  pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
  exit 0
fi

# Kill duplicate watcher instances on Polybar reload
for pid in $(pgrep -f "polybar/scripts/wifi.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

print_status() {
  if ! systemctl is-active --quiet iwd || ! iwctl device "$IFACE" show 2>/dev/null | grep -q "Powered.*on"; then
    echo "%{F#555555}󰖪%{F-}"
  elif iwctl station "$IFACE" show 2>/dev/null | grep -q "State.*connected"; then
    echo "%{F#a3c8e8}󰖩%{F-}"
  else
    echo "%{F#cccccc}󰖩%{F-}"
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
