# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias calc='qalc'
# Git-aware prompt (#a3c8e8 accent, #cc6666 on non-zero exit)
__git_branch() {
  local b
  b=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
  [[ -n "$b" ]] && printf " \[\e[38;2;208;168;92m\](%s)\[\e[0m\]" "$b"
}

__set_prompt() {
  local rc=$?
  local arrow="\[\e[38;2;163;200;232m\]❯\[\e[0m\]"
  (( rc != 0 )) && arrow="\[\e[38;2;204;102;102m\]❯\[\e[0m\]"
  PS1="\[\e[38;2;163;200;232m\]\W\[\e[0m\]$(__git_branch) ${arrow} "
}
PROMPT_COMMAND=__set_prompt

[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# Fast fuzzy search (fzf + fd)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS='--color=bg+:#222222,bg:#111111,spinner:#a3c8e8,hl:#a3c8e8,fg:#cccccc,header:#555555,info:#a3c8e8,pointer:#a3c8e8,marker:#a3c8e8,fg+:#ffffff,prompt:#a3c8e8,hl+:#a3c8e8 --border=sharp'

[[ -f /usr/share/fzf/key-bindings.bash ]] && source /usr/share/fzf/key-bindings.bash
[[ -f /usr/share/fzf/completion.bash ]] && source /usr/share/fzf/completion.bash

# System control shortcuts
alias dots='cd ~/.dotfiles'
alias reload='sys reload'
