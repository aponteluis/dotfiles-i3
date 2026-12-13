#!/usr/bin/env bash

STATE_FILE="/tmp/inhibit-mode"
SELF_MATCH="polybar/scripts/inhibit.sh --watch"

notify_watcher() {
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
}

if [[ "${1:-}" == "--toggle" ]]; then
  if [[ -f "$STATE_FILE" ]]; then
    rm -f "$STATE_FILE"
  else
    touch "$STATE_FILE"
  fi
  notify_watcher
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

is_busy() {
  [[ -f "$STATE_FILE" ]] && return 0
  i3-msg -t get_tree 2>/dev/null | grep -q '"fullscreen_mode":[12]' && return 0
  playerctl status 2>/dev/null | grep -q "^Playing$" && return 0
  return 1
}

last_state=""
sleep_pid=""
trap '[[ -n "$sleep_pid" ]] && kill "$sleep_pid" 2>/dev/null; exit 0' TERM INT
trap ':' USR1

while true; do
  if is_busy; then
    if [[ "$last_state" != "on" ]]; then
      xset s off -dpms >/dev/null 2>&1 || true
      last_state="on"
    fi
    if [[ -f "$STATE_FILE" ]]; then
      echo " %{F#d0a85c}󰅶%{F-} "
    else
      echo " %{F#a3c8e8}󰅶%{F-} "
    fi
  else
    if [[ "$last_state" != "off" ]]; then
      xset s 300 5 +dpms >/dev/null 2>&1 || true
      last_state="off"
    fi
    echo ""
  fi

  sleep 15 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
