plugins=(bundler osx rake ruby rails gem brew zsh-completions)
autoload -U compinit -u && compinit -u

setopt CORRECT
unsetopt inc_append_history
unsetopt share_history

# Colors when listing
export LD_BIND_NOW=1
export CLICOLOR=1
export LSCOLORS=GxBxhxDxfxhxhxhxhxcxcx

# Colors when using tab-completion in the command line
zstyle ':completion:*' list-colors "${(@s.:.)LS_COLORS}"
autoload -Uz compinit
compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Enable zsh syntax highlighting, from Homebrew (Apple Silicon, then Intel) or MacPorts
for _zsh_hl in /opt/homebrew /usr/local /opt/local; do
  if [ -f $_zsh_hl/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]; then
    source $_zsh_hl/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    break
  fi
done
unset _zsh_hl
