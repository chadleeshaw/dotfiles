# ── Environment ──────────────────────────────────────────────
export CLICOLOR=1
eval "$(/opt/homebrew/bin/brew shellenv)"
ulimit -n 2048

export EDITOR="nvim"
export GOPATH=$HOME/go
export GOBIN=$GOPATH/bin
export GEM_HOME=$HOME/.gem
export JAVA_HOME=/opt/homebrew/opt/openjdk
# export CLAUDE_CODE_USE_VERTEX=1

# History
HISTFILE=~/.zsh_history
HISTSIZE=200000
SAVEHIST=200000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE

# PATH (typeset -U drops duplicates)
typeset -U path
path=(
  $HOME/.agents/scripts
  $HOME/.local/bin
  /opt/homebrew/opt/openjdk/bin
  /opt/homebrew/opt/ruby/bin
  $path
  $GOBIN
)

# Secrets (API keys etc.) — not tracked in git
[ -f ~/.zsh_secrets ] && source ~/.zsh_secrets

# Machine/work-specific overrides — not tracked in git
[ -f ~/.zshrc.local ] && source ~/.zshrc.local

# Grok CLI
if [ -d "$HOME/.grok/bin" ]; then
  path=($HOME/.grok/bin $path)
  fpath=(~/.grok/completions/zsh $fpath)
fi

# ── Plugins, fzf, prompt ─────────────────────────────────────
source /opt/homebrew/opt/forgit/share/forgit/forgit.plugin.zsh

export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border'
export FZF_CTRL_T_OPTS="--preview '~/.config/zsh/fzf-preview.sh {}' --preview-window='right:60%:wrap' --bind='ctrl-/:toggle-preview'"
source ~/.config/zsh/fzf.zsh
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

export STARSHIP_CONFIG=~/.config/starship/starship.toml
eval "$(starship init zsh)"

# ── Functions and widgets ────────────────────────────────────
# Yazi - launch with Ctrl+Y, cd into directory on exit
function y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}
bindkey -s '^y' 'y\n'

# Pi - launch with Ctrl+O (or pass current prompt)
function _pi_zsh_widget() {
  if [[ -z "$BUFFER" ]]; then
    BUFFER="pi"
  else
    BUFFER="pi ${(qq)BUFFER}"
  fi
  zle accept-line
}
zle -N _pi_zsh_widget
bindkey '^o' _pi_zsh_widget

# ── Aliases ──────────────────────────────────────────────────
alias ls="eza --icons --group-directories-first"
alias ll="eza -lah --git --icons=auto --group-directories-first"
alias lt="eza -T -L 2 --git-ignore --icons=auto --group-directories-first"
alias vi='nvim'
alias vim='nvim'
alias x='exit'
alias c='clear'
alias claude='claude --dangerously-skip-permissions'
alias huh='ps aux | grep '
alias gs='git status'
alias ga='git add'
alias gc='git commit -m'
alias gp='git push'
alias renew='sudo ifconfig en6 down && sudo ifconfig en6 up'
alias k='kubecolor'
alias t='terraform'
alias m='mrmeseeks'
alias kx='kubectx'
alias kn='kubens'
alias sre='sre-tui'
alias code="open -a 'Visual Studio Code'"
alias ise='incus remote switch se'
alias isw='incus remote switch sw'
alias itp='incus remote switch tp'
alias gr="GOOS=darwin GOARCH=arm64 go run"
alias hcc="rm -rf $HOME/Library/Caches/helm/repository/* && rm -rf $HOME/Library/Caches/helmfile/*"
alias yqsort='yq -i '\''sort_keys(..)'\'''
alias cat='bat'

# ── Completion ───────────────────────────────────────────────
# After all fpath changes. -C skips the dump rebuild: after installing a
# tool with completions, run `rm ~/.zcompdump*` once.
autoload -Uz compinit && compinit -C
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' menu select

# kubectl completion is cached; regenerated when kubectl is upgraded
_kc=~/.cache/zsh/kubectl-completion.zsh
if [[ ! -s $_kc || $commands[kubectl] -nt $_kc ]]; then
  mkdir -p ${_kc:h} && kubectl completion zsh >| $_kc
fi
source $_kc
unset _kc
compdef kubecolor=kubectl

# zoxide: `z <part-of-path>` jumps, `zi` picks with fzf. Needs compinit first.
eval "$(zoxide init zsh)"

# ── Must stay last ───────────────────────────────────────────
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
