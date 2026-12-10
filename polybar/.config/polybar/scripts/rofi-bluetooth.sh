#!/usr/bin/env bash

power_state="no"
if systemctl is-active --quiet bluetooth; then
  power_state=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2}')
fi

if [[ "$power_state" == "yes" ]]; then
  toggle_opt="󰂲 Power off Bluetooth"
  scan_opt="󰂰 Scan devices (5s)"
  devices=$(bluetoothctl devices | while read -r _ mac name; do
    if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
      echo "󰂱 $name ($mac) [Connected]"
    else
      echo "󰂯 $name ($mac)"
    fi
  done)
  menu="$toggle_opt\n$scan_opt"
  [[ -n "$devices" ]] && menu="$menu\n$devices"
else
  menu="󰂯 Power on Bluetooth"
fi

chosen=$(echo -e "$menu" | rofi -dmenu -i -p "bt" -theme-str 'window {width: 320px;} listview {lines: 7;}')
[[ -z "$chosen" ]] && exit 0

case "$chosen" in
  *"Power on Bluetooth"*)
    rfkill unblock bluetooth >/dev/null 2>&1
    systemctl is-active --quiet bluetooth || sudo -n systemctl start bluetooth >/dev/null 2>&1
    sleep 0.4
    bluetoothctl power on >/dev/null 2>&1
    pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null || true
    ;;
  *"Power off Bluetooth"*)
    bluetoothctl power off >/dev/null 2>&1
    pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null || true
    ;;
  *"Scan devices"*)
    bluetoothctl --timeout 5 scan on >/dev/null 2>&1
    exec "$0"
    ;;
  *)
    mac=$(echo "$chosen" | grep -oE '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}')
    [[ -z "$mac" ]] && exit 0
    if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
      bluetoothctl disconnect "$mac" >/dev/null 2>&1
    else
      bluetoothctl pair "$mac" >/dev/null 2>&1
      bluetoothctl trust "$mac" >/dev/null 2>&1
      bluetoothctl connect "$mac" >/dev/null 2>&1
    fi
    pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null || true
    ;;
esac
