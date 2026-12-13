#!/usr/bin/env bash

SELF_MATCH="polybar/scripts/bluetooth.sh --watch"
[[ -d /sys/class/bluetooth/hci0 ]] || exit 0

notify_watcher() {
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
}

power_on() {
  rfkill unblock bluetooth >/dev/null 2>&1
  systemctl is-active --quiet bluetooth || sudo systemctl start bluetooth >/dev/null 2>&1 || true
  bluetoothctl power on >/dev/null 2>&1
}

case "${1:-}" in
  --toggle)
    if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
      bluetoothctl power off >/dev/null 2>&1
    else
      power_on
    fi
    sleep 0.25
    notify_watcher
    exit 0
    ;;
  --tui)
    if ! bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
      power_on
      notify_watcher
    fi
    exec xterm -T "tui-bt" -e bluetui
    ;;
esac

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

print_status() {
  local info
  info=$(bluetoothctl show 2>/dev/null)
  if [[ "$info" != *"Powered: yes"* ]]; then
    echo "%{F#555555}󰂲%{F-}"
  elif bluetoothctl devices Connected 2>/dev/null | grep -q "^Device"; then
    echo "%{F#8fbc8f}󰂱%{F-}"
  else
    echo "%{F#cccccc}󰂯%{F-}"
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
