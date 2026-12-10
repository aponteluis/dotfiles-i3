# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias calc='qalc'
PS1='[\u@\h \W]\$ '

[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# Fast fuzzy search (fzf + fd)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS='--color=bg+:#222222,bg:#111111,spinner:#a3c8e8,hl:#a3c8e8,fg:#cccccc,header:#555555,info:#a3c8e8,pointer:#a3c8e8,marker:#a3c8e8,fg+:#ffffff,prompt:#a3c8e8,hl+:#a3c8e8 --border=sharp'

[[ -f /usr/share/fzf/key-bindings.bash ]] && source /usr/share/fzf/key-bindings.bash
[[ -f /usr/share/fzf/completion.bash ]] && source /usr/share/fzf/completion.bash
