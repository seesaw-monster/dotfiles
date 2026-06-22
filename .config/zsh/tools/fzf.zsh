# fzf設定

# fuzzy finder
if command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh)
  # Ctrl-t is reserved for tmux prefix; move fzf file picker to Alt-i
  bindkey -r '^T'
  bindkey '^[i' fzf-file-widget

  # fzfのデフォルトオプション設定
  export FZF_DEFAULT_OPTS="
    --height 40%
		--layout=reverse
    --border
    --inline-info
    --preview 'bat --style=numbers --color=always --line-range :500 {}'
    --preview-window 'right:50%:wrap'
    --bind 'ctrl-/:toggle-preview'
    --color=fg:#d0d0d0,bg:#1c1c1c,hl:#5f87af
    --color=fg+:#d0d0d0,bg+:#262626,hl+:#5fd7ff
    --color=info:#afaf87,prompt:#d7005f,pointer:#af5fff
    --color=marker:#87ff00,spinner:#af5fff,header:#87afaf
  "

  # Ctrl-r (history search) does not need file preview
  export FZF_CTRL_R_OPTS="--no-preview"

  # bat がインストールされていない場合は cat にフォールバック
  if ! command -v bat >/dev/null 2>&1; then
    export FZF_DEFAULT_OPTS="
      --height 40%
      --layout=reverse
      --border
      --inline-info
      --preview 'cat {}'
      --preview-window 'right:50%:wrap'
      --bind 'ctrl-/:toggle-preview'
      --color=fg:#d0d0d0,bg:#1c1c1c,hl:#5f87af
      --color=fg+:#d0d0d0,bg+:#262626,hl+:#5fd7ff
      --color=info:#afaf87,prompt:#d7005f,pointer:#af5fff
      --color=marker:#87ff00,spinner:#af5fff,header:#87afaf
    "
  fi
fi

# fzfでファイル/ディレクトリを選択してnvimで開く
fzi() {
  local selected_file=$(fzf --walker=file,dir,follow,hidden \
    --preview 'if [ -d {} ]; then eza -Ta --color=always --icons {} 2>/dev/null || ls -la --color=always {}; else bat --style=numbers --color=always --line-range :500 {}; fi' \
    --preview-window 'right:50%:wrap')
  if [ -n "$selected_file" ]; then
    # 履歴にコマンドを追加
    print -s "nvim ${(q)selected_file}"
    nvim "$selected_file"
  fi
}

# fzfでディレクトリを選択してcdする（fdコマンドとの競合を避けるためfcdに変更）
fcd() {
  local selected_dir=$(find . -type d | fzf \
    --preview 'eza -Ta --color=always --icons {} 2>/dev/null || ls -la --color=always {}' \
    --preview-window 'right:50%:wrap')
  if [ -n "$selected_dir" ]; then
    # 履歴にコマンドを追加
    print -s "cd ${(q)selected_dir}"
    cd "$selected_dir"
  fi
}

# fzfでgit worktreeを選択してcdする
cdwt() {
  if ! git rev-parse --git-dir &>/dev/null; then
    echo "Error: not in a git repository" >&2
    return 1
  fi

  local selected
  selected=$(git worktree list | awk '{
    path=$1; name=path; sub(/.*\//, "", name); $1=""
    printf "%s\t%s\t%s\n", name, path, $0
  }' | fzf \
    --delimiter $'\t' \
    --with-nth '1' \
    --preview 'eza -Ta --color=always --icons {2} 2>/dev/null || ls -la --color=always {2}' \
    --preview-window 'right:50%:wrap' \
    --prompt 'worktree> ')
  if [ -n "$selected" ]; then
    local dir=$(echo "$selected" | cut -d$'\t' -f2)
    print -s "cd ${(q)dir}"
    cd "$dir"
  fi
}

# fzfでghq管理リポジトリを選択してcdする
gcd() {
  if ! command -v ghq >/dev/null 2>&1; then
    echo "Error: ghq is not installed. Run: brew install ghq" >&2
    return 1
  fi

  local selected_repo=$(ghq list --full-path | fzf \
    --delimiter='/' \
    --with-nth=-2.. \
    --preview 'bat --style=plain --color=always {}/README.md 2>/dev/null || cat {}/README.md 2>/dev/null || echo "No README.md found"' \
    --preview-window 'right:50%:wrap')
  if [ -n "$selected_repo" ]; then
    print -s "cd ${(q)selected_repo}"
    cd "$selected_repo"
  fi
}
