# fzf設定

# fuzzy finder
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
fi

# fzfでファイルを選択してnvimで開く
fzi() {
  local selected_file=$(fzf)
  if [ -n "$selected_file" ]; then
    nvim "$selected_file"
  fi
}

# fzfでディレクトリを選択してcdする
fd() {
  local selected_dir=$(find . -type d | fzf)
  if [ -n "$selected_dir" ]; then
    cd "$selected_dir"
  fi
}
