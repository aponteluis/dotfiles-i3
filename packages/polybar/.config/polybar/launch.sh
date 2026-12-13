#!/usr/bin/env bash

# 1. Apply display mode first to prevent bar geometry race conditions
if command -v xrandr >/dev/null 2>&1; then
  xrandr --output HDMI-1 --mode 1600x900 --rate 74.89 --primary 2>/dev/null || true
fi

# 2. Set wallpaper and update blurred lockscreen cache if needed
if [[ -f "$HOME/wallpaper.jpg" ]]; then
  command -v feh >/dev/null 2>&1 && feh --bg-fill "$HOME/wallpaper.jpg" &
  if command -v magick >/dev/null 2>&1 && [[ ! -f "$HOME/.cache/lockscreen.png" || "$HOME/wallpaper.jpg" -nt "$HOME/.cache/lockscreen.png" ]]; then
    mkdir -p "$HOME/.cache"
    magick "$HOME/wallpaper.jpg" -resize 1600x900^ -gravity center -extent 1600x900 \
      -blur 0x8 -fill "#111111" -colorize 55% "$HOME/.cache/lockscreen.png" 2>/dev/null &
  fi
fi

# 3. Terminate existing bar and watcher instances cleanly
polybar-msg cmd quit >/dev/null 2>&1 || true
pkill -x polybar 2>/dev/null || true
pkill -f "polybar/scripts/.*--watch" 2>/dev/null || true
while pgrep -u "$UID" -x polybar >/dev/null; do
pkill -f "polybar/scripts/" 2>/dev/null || true
  sleep 0.05
done

# 4. Resolve CPU coretemp hwmon path dynamically
HWMON_PATH=""
for dev in /sys/class/hwmon/hwmon*; do
  if [[ "$(cat "$dev/name" 2>/dev/null)" == "coretemp" && -r "$dev/temp1_input" ]]; then
    HWMON_PATH="$dev/temp1_input"
    break
  fi
done
export HWMON_PATH

# 5. Launch bar on all active monitors
if command -v xrandr >/dev/null 2>&1; then
  for m in $(xrandr --listactivemonitors | awk 'NR>1 {print $NF}'); do
    MONITOR="$m" polybar --reload main >/tmp/polybar.log 2>&1 &
  done
else
  polybar --reload main >/tmp/polybar.log 2>&1 &
fi
