#!/usr/bin/env bash

has_bt_hw() {
  compgen -G "/sys/class/bluetooth/hci*" >/dev/null 2>&1
}

power_on_bt() {
  if [[ ! -d "/usr/lib/modules/$(uname -r)" ]]; then
    notify-send -u critical "Bluetooth" "Reboot required to load new kernel modules"
    return 1
  fi

  rfkill unblock bluetooth >/dev/null 2>&1
  if ! systemctl is-active --quiet bluetooth; then
    sudo -n systemctl start bluetooth >/dev/null 2>&1
    sleep 0.5
  fi

  if ! has_bt_hw; then
    sudo -n modprobe btusb >/dev/null 2>&1
    sleep 0.5
  fi

  if ! bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    bluetoothctl power on >/dev/null 2>&1
    sleep 0.3
  fi
}

notify_watcher() {
  pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null || true
}

case "${1:-}" in
  --toggle)
    if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
      bluetoothctl power off >/dev/null 2>&1
    else
      power_on_bt
    fi
    sleep 0.2
    notify_watcher
    exit 0
    ;;
  --tui)
    power_on_bt
    notify_watcher
    xterm -T "tui-bt" -e bash -c 'bluetui || { echo ""; read -rp "bluetui exited with an error. Press Enter..."; }'
    notify_watcher
    exit 0
    ;;
esac

# Kill duplicate watcher instances on Polybar reload
for pid in $(pgrep -f "polybar/scripts/bluetooth.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

print_status() {
  if ! has_bt_hw || ! systemctl is-active --quiet bluetooth || ! bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    echo "%{F#555555}󰂲%{F-}"
  elif bluetoothctl devices Connected 2>/dev/null | grep -q "^Device"; then
    echo "%{F#a3c8e8}󰂱%{F-}"
  else
    echo "%{F#cccccc}󰂯%{F-}"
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
