#!/usr/bin/env bash
set -uo pipefail

SELF_MATCH="polybar/scripts/inhibit.sh --watch"
STATE_FILE="/tmp/inhibit-${UID}.state"
PREV_FILE="/tmp/inhibit-${UID}.prev"

if [[ "${1:-}" == "--toggle" ]]; then
  if [[ -f "$STATE_FILE" ]]; then
    read -r prev_t prev_c < "$PREV_FILE" 2>/dev/null || { prev_t=600; prev_c=600; }
    xset s "${prev_t:-600}" "${prev_c:-600}" +dpms 2>/dev/null || true
    rm -f "$STATE_FILE" "$PREV_FILE"
  else
    xset q 2>/dev/null | awk '
      /^Screen Saver:/ { in_ss=1; next }
      in_ss && $1 == "timeout:" { print $2, $4; exit }
    ' > "$PREV_FILE"
    xset s off -dpms 2>/dev/null || true
    : > "$STATE_FILE"
  fi
  pkill -USR1 -f "$SELF_MATCH" 2>/dev/null || true
  exit 0
fi

for pid in $(pgrep -f "$SELF_MATCH" 2>/dev/null || true); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done

print_status() {
  if [[ -f "$STATE_FILE" ]]; then
    echo " %{F#f2cc78}󰅶%{F-}"
  else
    echo " %{F#dce0e6}󰾪%{F-}"
  fi
}

SLEEP_PID=""
trap '[[ -n "$SLEEP_PID" ]] && kill "$SLEEP_PID" 2>/dev/null || true; exit 0' TERM INT EXIT
trap ':' USR1

while true; do
  print_status
  sleep infinity &
  SLEEP_PID=$!
  wait "$SLEEP_PID" 2>/dev/null || true
  kill "$SLEEP_PID" 2>/dev/null || true
  SLEEP_PID=""
done
