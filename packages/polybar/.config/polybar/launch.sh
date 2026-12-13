#!/usr/bin/env bash

# 1. Apply display mode and wallpaper before bar geometry calculation
if command -v xrandr >/dev/null 2>&1; then
  xrandr --output HDMI-1 --mode 1600x900 --rate 74.89 --primary 2>/dev/null || true
fi

if command -v feh >/dev/null 2>&1 && [[ -f "$HOME/wallpaper.jpg" ]]; then
  feh --bg-fill "$HOME/wallpaper.jpg"
  if command -v magick >/dev/null 2>&1 && [[ ! -f "$HOME/.cache/lockscreen.png" || "$HOME/wallpaper.jpg" -nt "$HOME/.cache/lockscreen.png" ]]; then
    mkdir -p "$HOME/.cache"
    magick "$HOME/wallpaper.jpg" -resize 1600x900^ -gravity center -extent 1600x900 -blur 0x8 -fill "#111111" -colorize 55% "$HOME/.cache/lockscreen.png" 2>/dev/null || true
  fi
fi

# 2. Terminate existing Polybar instances and wait for IPC socket release
polybar-msg cmd quit >/dev/null 2>&1 || killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do
  sleep 0.1
done

# 3. Detect CPU hardware thermal sensor (Intel / AMD)
HWMON_PATH=""
for dev in /sys/class/hwmon/hwmon*; do
  name=$(cat "$dev/name" 2>/dev/null)
  if [[ "$name" == "coretemp" || "$name" == "k10temp" || "$name" == "zenpower" ]]; then
    for input in "$dev"/temp*_input; do
      if [[ -r "$input" ]]; then
        HWMON_PATH="$input"
        break 2
      fi
    done
  fi
done
export HWMON_PATH

# 4. Launch Polybar on active monitors
if command -v xrandr >/dev/null 2>&1; then
  for m in $(xrandr --listactivemonitors | awk 'NR>1 {print $NF}'); do
    MONITOR=$m polybar --reload main >/tmp/polybar.log 2>&1 &
  done
else
  polybar --reload main >/tmp/polybar.log 2>&1 &
fi
