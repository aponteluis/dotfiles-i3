#!/usr/bin/env bash

MANUAL_FILE="/tmp/caffeine-manual"

if [[ "${1:-}" == "--toggle" ]]; then
  if [[ -f "$MANUAL_FILE" ]]; then
    rm -f "$MANUAL_FILE"
  else
    touch "$MANUAL_FILE"
  fi
  pkill -USR1 -f "polybar/scripts/inhibit.sh --watch" 2>/dev/null || true
  exit 0
fi

for pid in $(pgrep -f "polybar/scripts/inhibit.sh --watch"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

should_inhibit() {
  [[ -f "$MANUAL_FILE" ]] && return 0

  if command -v playerctl >/dev/null 2>&1; then
    playerctl -a status 2>/dev/null | grep -q "^Playing$" && return 0
  fi

  if command -v pactl >/dev/null 2>&1; then
    pactl list sink-inputs 2>/dev/null | grep -q "Corked: no" && return 0
  fi

  python3 - << 'PY' 2>/dev/null && return 0
import json, subprocess, sys

tree = json.loads(subprocess.check_output(["i3-msg", "-t", "get_tree"]))

def has_fullscreen_window(node):
    if node.get("window") is not None and node.get("fullscreen_mode") in (1, 2):
        return True
    return any(
        has_fullscreen_window(c)
        for c in node.get("nodes", []) + node.get("floating_nodes", [])
    )

sys.exit(0 if has_fullscreen_window(tree) else 1)
PY

  return 1
}

state=""
trap ':' USR1

while true; do
  if should_inhibit; then
    want="inhibited"
  else
    want="active"
  fi

  if [[ "$want" != "$state" ]]; then
    state="$want"
    if [[ "$state" == "inhibited" ]]; then
      xset s off -dpms 2>/dev/null || true
      echo " %{F#a3c8e8}󰅶%{F-} "
    else
      xset s 600 600 +dpms dpms 600 900 1200 2>/dev/null || true
      echo ""
    fi
  fi

  sleep 15 &
  sleep_pid=$!
  wait "$sleep_pid" 2>/dev/null || true
  kill "$sleep_pid" 2>/dev/null || true
done
