#!/usr/bin/env bash

pkill -f "playerctl --follow metadata" 2>/dev/null || true

playerctl --follow metadata --format '{{playerName}}|{{status}}|{{artist}}|{{title}}' 2>/dev/null | while IFS='|' read -r player status artist title; do
  if [[ -z "$status" || "$status" == "Stopped" || -z "$title" ]]; then
    echo ""
    continue
  fi

  case "${player,,}" in
    *spotify*) icon="󰓇" ;;
    *firefox*|*chromium*|*chrome*|*brave*) icon="󰗃" ;;
    *) icon="󰎆" ;;
  esac

  if [[ -n "$artist" && "$title" != *"$artist"* ]]; then
    text="$artist - $title"
  else
    text="$title"
  fi

  if (( ${#text} > 28 )); then
    text="${text:0:27}…"
  fi

  if [[ "$status" == "Playing" ]]; then
    echo " %{F#a3c8e8}${icon}%{F-} ${text} "
  else
    echo " %{F#555555}󰏤 ${text}%{F-} "
  fi
done
