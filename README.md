# dotfiles (main PC — Arch Linux + i3)

Minimal, low-latency Arch Linux + i3wm setup styled after `archbook` (`#111111` / `#b8bec6`), managed with GNU Stow.

## Stack

`linux-lts`, `i3-wm`, `polybar` (16px transparent), `picom` (GLX, zero-blur/zero-animation), `rofi`, `dunst`, `xterm`, `i3lock-color`, `pipewire`, `iwd`, `zram-generator`.

## Structure

- `home/shell` — `.bashrc`, `.bash_profile`, `.xinitrc`, `.Xresources`
- `home/wm` — `i3`, `polybar` + event-driven scripts, `picom`, `rofi`, `dunst`
- `home/theme` — `gtk-3.0`, `gtk-4.0`, `qt5ct`, `qt6ct`, `fontconfig`, `minimal-16` cursors
- `home/apps` — `btop`, `fastfetch`, `geany`, `mpv`, `yazi`, `zathura`, `mimeapps.list`
- `home/bin` — `sys`, `lockscreen`, `wallpaper-pick`, `wallpaper-set`, `day`, `night`
- `system/` — `/etc` drop-ins (`sysctl.d`, `zram`, `X11`, `sudoers.d`) and package/service inventories

## Usage

~~~bash
./install.sh --dry-run   # preview fresh install
./install.sh             # full install (packages + stow + /etc)
./install.sh --home      # stow user dotfiles only

sys status               # daemons, RAM/zram, failed units, broken symlinks
sys reload               # validate i3, reload Xresources, dunst, i3 & polybar
sys sync                 # export packages, enabled services & /etc configs to repo
~~~
