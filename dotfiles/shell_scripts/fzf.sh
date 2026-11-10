# -L follows symlinks
export FZF_DEFAULT_COMMAND='rg --files -L'
export FZF_DEFAULT_OPTS='--height 80%'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

if command -v fzf > /dev/null; then
  # https://github.com/junegunn/fzf?tab=readme-ov-file#setting-up-shell-integration
  if [ -n "$ZSH_VERSION" ]; then
    source <(fzf --zsh)
    [ -f $HOME/.fzf.zsh ] && source $HOME/.fzf.zsh
  else
    eval "$(fzf --bash)"
    [ -f $HOME/.fzf.bash ] && source $HOME/.fzf.bash
  fi

fi
