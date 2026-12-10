export XCURSOR_THEME=minimal-16
export XCURSOR_SIZE=16
export QT_QPA_PLATFORMTHEME=qt5ct

xrdb -merge ~/.Xresources
[[ -f /etc/profile.d/flatpak.sh ]] && source /etc/profile.d/flatpak.sh

[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

export CM_MAX_CLIPS=50

xset s 600 600
xset +dpms dpms 600 900 1200

exec i3
