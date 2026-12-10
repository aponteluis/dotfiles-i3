[[ -f ~/.bashrc ]] && . ~/.bashrc

[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"
[ -z "$DISPLAY" ] && [ "$XDG_VTNR" = 1 ] && exec startx
