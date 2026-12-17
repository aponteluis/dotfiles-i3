#!/usr/bin/env bash

wdir=(/sys/class/net/*/wireless)
[[ -e "${wdir[0]}" ]] || exit 1
IFACE=$(basename "$(dirname "${wdir[0]}")")

if ! systemctl is-active --quiet iwd; then
  rofi -e "iwd inactive: sudo systemctl enable --now iwd"
  exit 1
fi

if iwctl device "$IFACE" show 2>/dev/null | grep -q "Powered.*on"; then
  iwctl station "$IFACE" scan >/dev/null 2>&1
  sleep 0.8
  raw_nets=$(iwctl station "$IFACE" get-networks | sed -E 's/\x1B\[[0-9;]*[mK]//g' | tail -n +5 | grep -v '^[[:space:]]*$')
  nets=$(echo "$raw_nets" | sed -E 's/^>[[:space:]]+/󰖩 /; s/^[[:space:]]+/󰤨 /')
  menu="󰖪 Disable Wi-Fi\n󰑐 Rescan\n$nets"
else
  menu="󰖩 Enable Wi-Fi"
fi

chosen=$(echo -e "$menu" | rofi -dmenu -i -p "wifi")
[[ -z "$chosen" ]] && exit 0

case "$chosen" in
  *"Enable Wi-Fi"*)
    rfkill unblock wifi
    iwctl device "$IFACE" set-property Powered on
    pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
    ;;
  *"Disable Wi-Fi"*)
    iwctl device "$IFACE" set-property Powered off
    pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
    ;;
  *"Rescan"*)
    exec "$0"
    ;;
  *)
    security=$(echo "$chosen" | grep -oE '\b(psk|open|8021x|wep)\b' | tail -n1)
    ssid=$(echo "$chosen" | sed -E 's/^[󰖩󰤨[:space:]]+//; s/[[:space:]]+(psk|open|8021x|wep)([[:space:]].*)?$//' | xargs)
    [[ -z "$ssid" ]] && exit 0

    if iwctl known-networks list | sed -E 's/\x1B\[[0-9;]*[mK]//g' | grep -Fq "$ssid" || [[ "$security" == "open" ]]; then
      iwctl station "$IFACE" connect "$ssid"
    else
      pass=$(rofi -dmenu -password -p "pass ($ssid)")
      [[ -n "$pass" ]] && iwctl --passphrase "$pass" station "$IFACE" connect "$ssid"
    fi
    pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
    ;;
esac
