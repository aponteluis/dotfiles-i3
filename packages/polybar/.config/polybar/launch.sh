#!/usr/bin/env bash

# 1. Apply display mode first to prevent bar geometry race conditions
if command -v xrandr >/dev/null 2>&1; then
  xrandr --output HDMI-1 --mode 1600x900 --rate 74.89 --primary 2>/dev/null || true
fi

# 2. Restore active wallpaper (~/.fehbg first, fallback to ~/wallpaper*) and sync blurred lockscreen
WALLPAPER=""
if [[ -f "$HOME/.fehbg" ]]; then
  WALLPAPER=$(sed -n "s/.*'\([^']*\)'.*/\1/p" "$HOME/.fehbg" | head -n1)
  [[ -f "$WALLPAPER" ]] && "$HOME/.fehbg" >/dev/null 2>&1 &
fi

if [[ -z "$WALLPAPER" || ! -f "$WALLPAPER" ]]; then
  for candidate in "$HOME/wallpaper.jpg" "$HOME/wallpaper1.jpg" "$HOME/Pictures/wallpaper.jpg" "$HOME/Pictures/wallpaper.png"; do
    if [[ -f "$candidate" ]]; then
      WALLPAPER="$candidate"
      command -v feh >/dev/null 2>&1 && feh --bg-fill "$WALLPAPER" &
      break
    fi
  done
fi

if [[ -n "$WALLPAPER" && -f "$WALLPAPER" ]] && command -v magick >/dev/null 2>&1; then
  if [[ ! -f "$HOME/.cache/lockscreen.png" || "$WALLPAPER" -nt "$HOME/.cache/lockscreen.png" || $(stat -c%s "$HOME/.cache/lockscreen.png" 2>/dev/null || echo 0) -lt 20000 ]]; then
    mkdir -p "$HOME/.cache"
    magick "$WALLPAPER" -resize 1600x900^ -gravity center -extent 1600x900 \
      -blur 0x8 -fill "#111111" -colorize 55% "$HOME/.cache/lockscreen.png" 2>/dev/null &
  fi
fi

# 3. Terminate existing bar and all script watchers cleanly
polybar-msg cmd quit >/dev/null 2>&1 || true
pkill -x polybar 2>/dev/null || true
pkill -f "polybar/scripts/.*\.(sh|py)" 2>/dev/null || true
for _ in $(seq 1 40); do
  pgrep -u "$UID" -x polybar >/dev/null || break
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
: > /tmp/polybar.log
if command -v xrandr >/dev/null 2>&1; then
  for m in $(xrandr --listactivemonitors | awk 'NR>1 {print $NF}'); do
    MONITOR="$m" polybar --reload main >>/tmp/polybar.log 2>&1 &
  done
else
  polybar --reload main >>/tmp/polybar.log 2>&1 &
fi
