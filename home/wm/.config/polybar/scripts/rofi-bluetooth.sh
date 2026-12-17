#!/usr/bin/env bash

compgen -G "/sys/class/bluetooth/hci*" >/dev/null 2>&1 || exit 1

if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
  devices=$(bluetoothctl devices | sed 's/^Device //')
  menu="󰂲 Disable Bluetooth\n$devices"
else
  menu="󰂯 Enable Bluetooth"
fi

chosen=$(echo -e "$menu" | rofi -dmenu -i -p "bt")
[[ -z "$chosen" ]] && exit 0

case "$chosen" in
  *"Enable Bluetooth"*)
    ~/.config/polybar/scripts/bluetooth.sh --toggle
    ;;
  *"Disable Bluetooth"*)
    ~/.config/polybar/scripts/bluetooth.sh --toggle
    ;;
  *)
    mac=$(awk '{print $1}' <<< "$chosen")
    [[ -z "$mac" ]] && exit 0
    if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
      bluetoothctl disconnect "$mac" >/dev/null 2>&1
    else
      bluetoothctl connect "$mac" >/dev/null 2>&1
    fi
    pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null || true
    ;;
esac
