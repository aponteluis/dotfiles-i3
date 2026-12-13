#!/usr/bin/env bash

SELF_MATCH="polybar/scripts/updates.sh --watch"

if [[ "${1:-}" == "--update" ]]; then
  xterm -T "tui-sys" -e bash -c 'sudo pacman -Syu; echo ""; read -rp "Press Enter to close..."'
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

print_status() {
  local count
  count=$(checkupdates 2>/dev/null | wc -l)
  if [[ "$count" =~ ^[0-9]+$ ]] && (( count > 0 )); then
    echo " %{F#d0a85c}󰏔%{F-} ${count} "
  else
    echo ""
  fi
}

sleep_pid=""
trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' TERM INT
trap ':' USR1

sleep 3
while true; do
  print_status
  sleep 3600 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
