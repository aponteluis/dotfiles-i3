#!/usr/bin/env bash

chosen=$(printf "󰌾  Lock\n󰤄  Suspend\n󰍃  Logout\n󰜉  Reboot\n⏻  Shutdown" | \
  rofi -dmenu -i -p "sys" -theme-str 'window {width: 210px;} listview {lines: 5;}')

case "$chosen" in
  *"Lock"*)     i3lock -i ~/.cache/lockscreen.png -c 111111 ;;
  *"Suspend"*)  i3lock -i ~/.cache/lockscreen.png -c 111111 && systemctl suspend ;;
  *"Logout"*)   i3-msg exit ;;
  *"Reboot"*)   systemctl reboot ;;
  *"Shutdown"*) systemctl poweroff ;;
esac
