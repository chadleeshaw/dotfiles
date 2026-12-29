# Setup fzf
# ---------
if [[ ! "$PATH" == */opt/homebrew/opt/fzf/bin* ]]; then
  PATH="${PATH:+${PATH}:}/opt/homebrew/opt/fzf/bin"
fi

# Auto-completion
# ---------------
[[ $- == *i* ]] && source "/opt/homebrew/opt/fzf/shell/completion.zsh" 2> /dev/null

# Key bindings
# ------------
source "/opt/homebrew/opt/fzf/shell/key-bindings.zsh"

# fp - Find and preview files/directories, then open selected in $EDITOR
fp() {
  local selection
  selection=$(
    fd --hidden --follow --exclude .git \
      | fzf \
          --preview '~/.config/zsh/fzf-preview.sh {}' \
          --preview-window='right:60%:wrap' \
          --bind='ctrl-/:toggle-preview' \
          --header='CTRL-/ to toggle preview | ENTER to open'
  )
  [[ -n "$selection" ]] && ${EDITOR:-nvim} "$selection"
}

# ZSH widget: bind fp to CTRL-F so it works at the command line
_fzf_find_preview_widget() {
  local result
  result=$(
    fd --hidden --follow --exclude .git \
      | fzf \
          --preview '~/.config/zsh/fzf-preview.sh {}' \
          --preview-window='right:60%:wrap' \
          --bind='ctrl-/:toggle-preview' \
          --header='CTRL-/ to toggle preview | ENTER to insert path'
  )
  if [[ -n "$result" ]]; then
    LBUFFER="${LBUFFER}${result}"
    zle redisplay
  fi
}
zle -N _fzf_find_preview_widget
bindkey '^F' _fzf_find_preview_widget

# pv - Preview a specific file directly without fzf
pv() {
  if [[ -z "$1" ]]; then
    echo "Usage: pv <file>"
    return 1
  fi
  local f="$1"
  local -a BAT=(bat --paging=always '--pager=less -RX' --color=always --style=numbers,changes)
  if [ -d "$f" ]; then
    eza --icons --group-directories-first --tree --level=2 --color=always "$f"
  else
    case "$f" in
      *.pdf)
        pdftotext -l 10 "$f" - 2>/dev/null | "${BAT[@]}" --style=plain ;;
      *.docx|*.rtf|*.odt|*.epub)
        pandoc --to=markdown "$f" 2>/dev/null | "${BAT[@]}" --style=plain --language=markdown ;;
      *.md|*.markdown)
        mdless "$f" 2>/dev/null || "${BAT[@]}" "$f" ;;
      *)
        "${BAT[@]}" "$f" 2>/dev/null || cat "$f" ;;
    esac
  fi
}
