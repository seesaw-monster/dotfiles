# PATH設定の読み込み ---------------------------------
source ~/.config/zsh/path.zsh

# Auto-start tmux ---------------------------------
if [[ -z "$TMUX" ]] && command -v tmux >/dev/null 2>&1; then
  exec tmux new-session -A -s main
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# プラグイン管理 ---------------------------------
# zplug
export ZPLUG_HOME=/opt/homebrew/opt/zplug
if [ -f $ZPLUG_HOME/init.zsh ]; then
  source $ZPLUG_HOME/init.zsh
fi

# 自身を管理
zplug "zplug/zplug", hook-build:'zplug --self-manage'

# コマンド補完
zplug "zsh-users/zsh-completions"
# 過去のコマンドを自動的に補完
zplug "zsh-users/zsh-autosuggestions"
# コマンドの色付け
zplug "zdharma-continuum/fast-syntax-highlighting"
# 使えていない alias を指摘
zplug "MichaelAquilina/zsh-you-should-use"
# bat
zplug "fdellwing/zsh-bat"
# zsh theme
zplug romkatv/powerlevel10k, as:theme, depth:1

# なければインストール
if ! zplug check --verbose; then
    printf "Install? [y/N]: "
    if read -q; then
        echo; zplug install
    fi
fi

zplug load

# mise completion: fpath にキャッシュして compinit に検出させる
_mise_fpath="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
if [[ ! -f "$_mise_fpath/_mise" || "$commands[mise]" -nt "$_mise_fpath/_mise" ]]; then
  mkdir -p "$_mise_fpath"
  mise completion zsh >| "$_mise_fpath/_mise"
fi
fpath=("$_mise_fpath" $fpath)
unset _mise_fpath

# 補完システムの初期化 ---------------------------------
autoload -U compinit && compinit

# 環境変数 ---------------------------------
export HISTFILE=~/.zsh_history
export HISTSIZE=10000
export SAVEHIST=10000
setopt INC_APPEND_HISTORY
unsetopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
export EDITOR=nvim
export MANPAGER="nvim +Man!"

# zsh-autosuggestions
export ZSH_AUTOSUGGEST_USE_ASYNC=true
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20

# エイリアスの読み込み ---------------------------------
source ~/.config/zsh/aliases/shell.zsh
source ~/.config/zsh/aliases/tools.zsh
source ~/.config/zsh/aliases/git.zsh

# 外部ツールの設定読み込み ---------------------------------
source ~/.config/zsh/tools/atcoder.zsh
source ~/.config/zsh/tools/utils.zsh
source ~/.config/zsh/tools/fzf.zsh
source ~/.config/zsh/tools/zoxide.zsh
source ~/.config/zsh/tools/yazi.zsh
source ~/.config/zsh/tools/kiro.zsh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# mise
eval "$(mise activate zsh)"

# ローカル設定の読み込み（個人情報・秘密情報用）---------------------------------
# 環境変数やトークンなど、Git管理したくない設定を ~/.config/zsh/.zshrc.local に記載
if [ -f ~/.config/zsh/.zshrc.local ]; then
  source ~/.config/zsh/.zshrc.local
fi

# Completion ---------------------------------
source ~/.config/zsh/tools/completion.zsh

# Emacs Keybind---------------------------------
bindkey -e
