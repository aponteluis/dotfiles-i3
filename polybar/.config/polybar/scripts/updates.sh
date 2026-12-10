#!/usr/bin/env bash

if [[ "${1:-}" == "--update" ]]; then
  xterm -T "tui-sys" -e bash -c '
    sudo pacman -Syu
    command -v yay >/dev/null 2>&1 && yay -Sua
    command -v paru >/dev/null 2>&1 && paru -Sua
    echo ""
    read -rp "Press Enter to close..."
  '
  pkill -USR1 -f "polybar/scripts/updates.sh --watch" 2>/dev/null || true
  exit 0
fi

# Kill duplicate watcher instances on Polybar reload
for pid in $(pgrep -f "polybar/scripts/updates.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

print_status() {
  # Wait up to 15s for network readiness after session start
  for _ in {1..15}; do
    ip -4 route get 1.1.1.1 >/dev/null 2>&1 && break
    sleep 1
  done

  official=$(checkupdates 2>/dev/null | wc -l)
  aur=0
  if command -v yay >/dev/null 2>&1; then
    aur=$(yay -Qua 2>/dev/null | wc -l)
  elif command -v paru >/dev/null 2>&1; then
    aur=$(paru -Qua 2>/dev/null | wc -l)
  fi

  total=$((official + aur))
  if (( total > 0 )); then
    echo " %{F#d0a85c}󰏔%{F-} ${total} "
  else
    echo " %{F#555555}󰏔 0%{F-} "
  fi
}

trap ':' USR1
while true; do
  print_status
  sleep 7200 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
