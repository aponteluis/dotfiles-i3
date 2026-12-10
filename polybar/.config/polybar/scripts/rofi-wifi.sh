#!/usr/bin/env bash

wdir=(/sys/class/net/*/wireless)
[[ -e "${wdir[0]}" ]] || exit 1
IFACE=$(basename "$(dirname "${wdir[0]}")")

if ! systemctl is-active --quiet iwd; then
  rofi -e "Run: sudo systemctl enable --now iwd"
  exit 1
fi

state=$(iwctl device "$IFACE" show 2>/dev/null | awk '/Powered/ {print $NF}')

if [[ "$state" == "on" ]]; then
  iwctl station "$IFACE" scan >/dev/null 2>&1
  sleep 1
  raw_nets=$(iwctl station "$IFACE" get-networks | sed -r 's/\x1B\[[0-9;]*[mK]//g' | tail -n +5 | grep -v '^[[:space:]]*$')
  nets=$(echo "$raw_nets" | sed -E 's/^>[[:space:]]+/󰖩 /; s/^[[:space:]]+/󰤨 /')
  menu="󰖪 Power off Wi-Fi\n󰑐 Scan networks\n$nets"
else
  menu="󰖩 Power on Wi-Fi"
fi

chosen=$(echo -e "$menu" | rofi -dmenu -i -p "wifi" -theme-str 'window {width: 320px;} listview {lines: 7;}')
[[ -z "$chosen" ]] && exit 0

case "$chosen" in
  *"Power on Wi-Fi"*)
    rfkill unblock wifi >/dev/null 2>&1
    iwctl device "$IFACE" set-property Powered on >/dev/null 2>&1
    pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
    ;;
  *"Power off Wi-Fi"*)
    iwctl device "$IFACE" set-property Powered off >/dev/null 2>&1
    pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
    ;;
  *"Scan networks"*)
    exec "$0"
    ;;
  *)
    security=$(echo "$chosen" | grep -oE '\b(psk|open|8021x|wep)\b' | tail -n1)
    ssid=$(echo "$chosen" | sed -E 's/^[󰖩󰤨[:space:]]+//; s/[[:space:]]+(psk|open|8021x|wep)[[:space:]]+[*]+.*$//')
    [[ -z "$ssid" ]] && exit 0

    if iwctl known-networks list | sed -r 's/\x1B\[[0-9;]*[mK]//g' | grep -Fq "$ssid" || [[ "$security" == "open" ]]; then
      iwctl station "$IFACE" connect "$ssid"
    else
      pass=$(rofi -dmenu -password -p "pass ($ssid)")
      [[ -n "$pass" ]] && iwctl --passphrase "$pass" station "$IFACE" connect "$ssid"
    fi
    pkill -USR1 -f "polybar/scripts/wifi.sh --watch" 2>/dev/null || true
    ;;
esac
