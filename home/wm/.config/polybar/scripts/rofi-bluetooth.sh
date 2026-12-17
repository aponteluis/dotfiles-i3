#!/usr/bin/env bash

if systemctl is-active --quiet bluetooth && bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
  devices=$(bluetoothctl devices 2>/dev/null | sed 's/^Device //')
  menu="󰂲 Disable Bluetooth\n$devices"
else
  menu="󰂯 Enable Bluetooth"
fi

chosen=$(echo -e "$menu" | rofi -dmenu -i -p "bt")
if [[ -z "$chosen" ]]; then
  exit 0
fi

case "$chosen" in
  *"Enable Bluetooth"*|*"Disable Bluetooth"*)
    ~/.config/polybar/scripts/bluetooth.sh --toggle
    ;;
  *)
    mac=$(awk '{print $1}' <<< "$chosen")
    if [[ -z "$mac" ]]; then
      exit 0
    fi
    if bluetoothctl info "$mac" 2>/dev/null | grep -q "Connected: yes"; then
      bluetoothctl disconnect "$mac" >/dev/null 2>&1
    else
      bluetoothctl connect "$mac" >/dev/null 2>&1
    fi
    pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null || true
    ;;
esac
