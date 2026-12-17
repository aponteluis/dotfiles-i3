#!/usr/bin/env bash

has_bt_hw() {
  compgen -G "/sys/class/bluetooth/hci*" >/dev/null 2>&1
}

power_on_bt() {
  if [[ ! -d "/usr/lib/modules/$(uname -r)" ]]; then
    notify-send -u critical "Bluetooth" "Reinicia el equipo para cargar los módulos del nuevo kernel"
    return 1
  fi

  rfkill unblock bluetooth >/dev/null 2>&1
  if ! has_bt_hw; then
    sudo -n modprobe btusb >/dev/null 2>&1
    sleep 0.6
  fi

  if ! systemctl is-active --quiet bluetooth; then
    sudo -n systemctl start bluetooth >/dev/null 2>&1
    sleep 0.5
  fi

  if ! bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    bluetoothctl power on >/dev/null 2>&1
    sleep 0.3
  fi
}

if [[ "$1" == "--toggle" ]]; then
  if bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    bluetoothctl power off >/dev/null 2>&1
  else
    power_on_bt
  fi
  sleep 0.2
  pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null
  exit 0
fi

if [[ "$1" == "--tui" ]]; then
  power_on_bt
  pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null
  xterm -T "tui-bt" -e bash -c 'bluetui || { echo ""; read -rp "bluetui terminó con error. Presiona Enter..."; }'
  pkill -USR1 -f "polybar/scripts/bluetooth.sh --watch" 2>/dev/null
  exit 0
fi

for pid in $(pgrep -f "polybar/scripts/bluetooth.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

print_status() {
  if ! has_bt_hw || ! systemctl is-active --quiet bluetooth || ! bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
    echo "%{F#a0a6ae}󰂲%{F-}"
  elif bluetoothctl devices Connected 2>/dev/null | grep -q "^Device"; then
    echo "%{F#ffffff}󰂱%{F-}"
  else
    echo "%{F#dce0e6}󰂯%{F-}"
  fi
}

trap ':' USR1
sleep_pid=""
trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' TERM INT

while true; do
  print_status
  sleep 20 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
