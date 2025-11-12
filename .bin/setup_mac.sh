#!/bin/bash

# ==============================================
# macOS セットアップスクリプト
# ==============================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

# 色付き出力
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

echo_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

echo_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo_step() {
    echo -e "${BLUE}[STEP]${NC} $1"
}

# バックアップディレクトリを作成
create_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        mkdir -p "$BACKUP_DIR"
        echo_info "バックアップディレクトリを作成しました: $BACKUP_DIR"
    fi
}

# ファイルまたはディレクトリをバックアップ
backup_if_exists() {
    local target=$1
    if [ -e "$target" ] || [ -L "$target" ]; then
        echo_warning "既存の $target をバックアップします"
        create_backup_dir
        mv "$target" "$BACKUP_DIR/"
    fi
}

# シンボリックリンクを作成
create_symlink() {
    local source=$1
    local target=$2

    backup_if_exists "$target"

    ln -sf "$source" "$target"
    echo_info "シンボリックリンクを作成: $target -> $source"
}

# Homebrewがインストールされているか確認
check_homebrew() {
    if ! command -v brew &> /dev/null; then
        echo_error "Homebrewがインストールされていません"
        echo_info "Homebrewをインストールしています..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

        # Homebrew初期化（.zprofileで管理）
        if [[ $(uname -m) == "arm64" ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        else
            eval "$(/usr/local/bin/brew shellenv 2>/dev/null || true)"
        fi
    else
        echo_info "Homebrew: インストール済み"
    fi
}

# Caskアプリケーションを安全にインストール
install_cask_if_needed() {
    local cask_name=$1

    if brew list --cask "$cask_name" &> /dev/null; then
        echo_info "$cask_name: インストール済み"
    else
        echo_info "$cask_name をインストールしています..."
        if brew install --cask "$cask_name"; then
            echo_info "$cask_name のインストールが完了しました"
        else
            echo_warning "$cask_name のインストールに失敗しました（スキップします）"
        fi
    fi
}

# ==============================================
# メインセットアップ処理
# ==============================================

echo_info "=========================================="
echo_info "macOS セットアップを開始します"
echo_info "=========================================="
echo ""

# Homebrewのチェックとインストール
echo_step "1. Homebrewのセットアップ"
check_homebrew
echo ""

# Homebrewパッケージのインストール
echo_step "2. 必須パッケージのインストール"
echo_info "Homebrewパッケージをインストールしています..."

# 基本的な開発ツール
brew install git
brew install neovim
brew install mise

# シェル関連
brew install zsh
brew install zplug

# ウィンドウマネージャー
brew install koekeishiya/formulae/yabai
brew install koekeishiya/formulae/skhd

# ターミナル
install_cask_if_needed wezterm

echo_info "パッケージのインストールが完了しました"
echo ""

# Dotfilesのセットアップ
echo_step "3. Dotfilesの配置"

# Git設定
echo_info "Git設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/git" "$HOME/.config/git"
create_symlink "$DOTFILES_DIR/.config/git/.gitconfig" "$HOME/.gitconfig"

# .gitconfig.local の確認
if [ ! -f "$HOME/.config/git/.gitconfig.local" ]; then
    echo_warning "~/.config/git/.gitconfig.local が存在しません"
    echo_info "テンプレートからコピーしています..."
    cp "$DOTFILES_DIR/.config/git/.gitconfig.local.template" "$HOME/.config/git/.gitconfig.local"
    echo_warning "~/.config/git/.gitconfig.local を編集して、YOUR_NAME と YOUR_EMAIL を設定してください"
fi

# Zsh設定
echo_info "Zsh設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/zsh" "$HOME/.config/zsh"
create_symlink "$DOTFILES_DIR/.config/zsh/.zprofile" "$HOME/.zprofile"
create_symlink "$DOTFILES_DIR/.config/zsh/.zshrc" "$HOME/.zshrc"

# Neovim設定
echo_info "Neovim設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/nvim" "$HOME/.config/nvim"

# Wezterm設定
echo_info "Wezterm設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/wezterm" "$HOME/.config/wezterm"

# Yabai設定
echo_info "Yabai設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/yabai" "$HOME/.config/yabai"

# Skhd設定
echo_info "Skhd設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/skhd" "$HOME/.config/skhd"

# Mise設定
echo_info "Mise設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/mise" "$HOME/.config/mise"

# config.local.toml の確認
if [ ! -f "$HOME/.config/mise/config.local.toml" ]; then
    echo_warning "~/.config/mise/config.local.toml が存在しません"
    echo_info "テンプレートからコピーしています..."
    cp "$DOTFILES_DIR/.config/mise/config.local.toml.template" "$HOME/.config/mise/config.local.toml"
    echo_warning "~/.config/mise/config.local.toml を編集して、個人固有のタスクを設定してください"
fi

# Claude設定
echo_info "Claude設定をインストール中..."
create_symlink "$DOTFILES_DIR/.config/claude" "$HOME/.claude"

echo ""

# サービスの起動
echo_step "4. サービスの起動"
echo_info "Yabaiサービスを起動しています..."
yabai --start-service || echo_warning "Yabaiの起動に失敗しました（初回は手動設定が必要な場合があります）"

echo_info "Skhdサービスを起動しています..."
skhd --start-service || echo_warning "Skhdの起動に失敗しました（初回は手動設定が必要な場合があります）"

echo ""

# ==============================================
# 完了メッセージ
# ==============================================

echo_info "=========================================="
echo_info "macOS セットアップが完了しました！"
echo_info "=========================================="
echo ""

if [ -d "$BACKUP_DIR" ]; then
    echo_warning "既存の設定ファイルは以下にバックアップされています:"
    echo_warning "$BACKUP_DIR"
    echo ""
fi

echo_info "次のステップ:"
echo "  1. ~/.config/git/.gitconfig.local を編集して個人情報を設定"
echo "     vim ~/.config/git/.gitconfig.local"
echo ""
echo "  2. ~/.config/mise/config.local.toml を編集して個人固有のタスクを設定"
echo "     vim ~/.config/mise/config.local.toml"
echo ""
echo "  3. YabaiとSkhdのアクセシビリティ権限を設定"
echo "     システム設定 > プライバシーとセキュリティ > アクセシビリティ"
echo ""
echo "  4. シェルを再起動"
echo "     exec \$SHELL"
echo ""
echo "  5. 必要に応じて追加のHomebrewパッケージをインストール"
echo "     brew bundle # Brewfileがある場合"
echo ""
