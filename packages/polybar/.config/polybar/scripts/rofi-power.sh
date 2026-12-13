#!/usr/bin/env bash

opt_lock="󰌾  Lock"
opt_logout="󰍃  Log out"
opt_suspend="󰤄  Suspend"
opt_reboot="󰜉  Reboot"
opt_shutdown="⏻  Power off"

chosen=$(printf "%s\n%s\n%s\n%s\n%s" \
  "$opt_lock" "$opt_logout" "$opt_suspend" "$opt_reboot" "$opt_shutdown" | \
  rofi -dmenu -i -p "sys" -theme-str 'window {width: 220px;} listview {lines: 5;}')

case "$chosen" in
  "$opt_lock")
    i3lock -i ~/.cache/lockscreen.png -c 111111
    ;;
  "$opt_logout")
    i3-msg exit
    ;;
  "$opt_suspend")
    i3lock -i ~/.cache/lockscreen.png -c 111111 && sudo -n systemctl suspend || notify-send "System" "Failed to suspend"
    ;;
  "$opt_reboot")
    sudo -n systemctl reboot || notify-send "System" "Failed to reboot"
    ;;
  "$opt_shutdown")
    sudo -n systemctl poweroff || notify-send "System" "Failed to power off"
    ;;
esac
