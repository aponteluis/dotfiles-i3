#!/usr/bin/env bash

for pid in $(pgrep -f "polybar/scripts/media.sh"); do
  [[ "$pid" != "$$" ]] && kill "$pid" 2>/dev/null
done

pkill -f "playerctl --follow metadata" 2>/dev/null || true
trap 'pkill -P $$ 2>/dev/null || true' EXIT

playerctl --follow metadata --format '{{playerName}}|{{status}}|{{artist}}|{{title}}' 2>/dev/null | while IFS='|' read -r player status artist title; do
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

  (( ${#text} > 30 )) && text="${text:0:29}…"

  if [[ "$status" == "Playing" ]]; then
    echo " %{F#a3c8e8}${icon}%{F-} ${text} "
  else
    echo " %{F#555555}󰏤 ${text}%{F-} "
  fi
done
