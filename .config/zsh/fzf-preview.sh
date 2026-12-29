#!/usr/bin/env bash
# fzf CTRL-T preview: directory tree or a type-aware file preview.
f=$1
bat_fallback() { bat --color=always --style=numbers,changes --line-range=:200 "$f" 2>/dev/null || cat "$f"; }

if [ -d "$f" ]; then
  eza --icons --group-directories-first --tree --level=2 --color=always "$f"
  exit
fi

case $f in
  *.pdf)                      pdftotext -l 10 "$f" - 2>/dev/null | head -200 ;;
  *.docx|*.rtf|*.odt|*.epub)  pandoc --to=plain "$f" 2>/dev/null | head -200 ;;
  *.md|*.markdown)            mdless "$f" 2>/dev/null | head -200 || bat_fallback ;;
  *.json)                     jq --color-output . "$f" 2>/dev/null | head -200 || bat_fallback ;;
  *.yaml|*.yml)               yq --colors . "$f" 2>/dev/null | head -200 || bat_fallback ;;
  *)                          bat_fallback ;;
esac
