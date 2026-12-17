#!/usr/bin/env bash
ip -4 route get 1.1.1.1 | awk '{printf "%s", $7; exit}' | xclip -selection clipboard && notify-send "Network" "Local IP copied"
