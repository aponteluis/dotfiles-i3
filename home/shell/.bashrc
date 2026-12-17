# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias calc='qalc'

# Zero-fork Git branch reader (Archbook style: #ffffff dir, #d4d8de branch/arrow, #cc6666 on error)
__git_branch() {
  local dir="$PWD" head
  while [[ -n "$dir" ]]; do
    if [[ -f "$dir/.git/HEAD" ]]; then
      read -r head < "$dir/.git/HEAD"
      if [[ "$head" == ref:\ refs/heads/* ]]; then
        printf ' \001\e[38;2;184;190;198m\002%s\001\e[0m\002' "${head#ref: refs/heads/}"
      else
        printf ' \001\e[38;2;184;190;198m\002%s\001\e[0m\002' "${head:0:7}"
      fi
      return
    fi
    dir="${dir%/*}"
  done
}

__set_prompt() {
  local rc=$?
  local arrow="\[\e[38;2;212;216;222m\]❯\[\e[0m\]"
  (( rc != 0 )) && arrow="\[\e[38;2;204;102;102m\]❯\[\e[0m\]"
  PS1="\[\e[38;2;255;255;255m\]\W\[\e[0m\]$(__git_branch) ${arrow} "
}
PROMPT_COMMAND=__set_prompt

[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# Fast fuzzy search (fzf + fd)
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS='--color=bg+:#222222,bg:#111111,spinner:#b8bec6,hl:#b8bec6,fg:#cccccc,header:#555555,info:#b8bec6,pointer:#b8bec6,marker:#b8bec6,fg+:#ffffff,prompt:#b8bec6,hl+:#b8bec6 --border=sharp'

[[ -f /usr/share/fzf/key-bindings.bash ]] && source /usr/share/fzf/key-bindings.bash
[[ -f /usr/share/fzf/completion.bash ]] && source /usr/share/fzf/completion.bash

# System control shortcuts
alias dots='cd ~/.dotfiles'
alias reload='sys reload'
