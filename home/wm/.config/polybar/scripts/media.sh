#!/usr/bin/env bash

for pid in $(pgrep -f "polybar/scripts/media.sh"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null || true
done
pkill -f "playerctl --follow metadata" 2>/dev/null || true

exec 9>/tmp/polybar-media.lock
flock -n 9 || exit 0

coproc PLAYERCTL { exec playerctl --follow metadata --format '{{playerName}}|{{status}}|{{artist}}|{{title}}' 2>/dev/null 9>&-; }
trap 'kill "$PLAYERCTL_PID" 2>/dev/null || true; exit 0' TERM INT EXIT

while IFS='|' read -r -u "${PLAYERCTL[0]}" player status artist title; do
  if [[ -z "$status" || "$status" == "Stopped" || -z "$title" ]]; then
    echo ""
    continue
  fi

  case "${player,,}" in
    *spotify*) icon="󰓇" ;;
    *librewolf*|*firefox*|*chromium*|*chrome*|*brave*) icon="󰗃" ;;
    *) icon="󰎆" ;;
  esac

  if [[ -n "$artist" && "$title" != *"$artist"* ]]; then
    text="$artist - $title"
  else
    text="$title"
  fi

  if (( ${#text} > 26 )); then
    text="${text:0:25}…"
  fi

  if [[ "$status" == "Playing" ]]; then
    echo "%{F#ffffff}${icon}%{F-} ${text}"
  else
    echo "%{F#a0a6ae}󰏤 ${text}%{F-}"
  fi
done
