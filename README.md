# Dotfiles

macOS環境の設定ファイル一元管理リポジトリ

## 📁 構成

```
dotfiles/
├── .gitignore              # 認証情報・個人情報の除外設定
├── README.md               # このファイル
├── .bin/                   # 実行可能スクリプト
│   └── setup_mac.sh       # macOS完全セットアップスクリプト
├── .config/                # アプリケーション設定
│   ├── git/               # Git設定
│   │   ├── .gitconfig    # Git設定ファイル（個人情報なし）
│   │   ├── .gitconfig.local.template  # 個人情報設定テンプレート
│   │   └── ignore        # グローバルignoreファイル
│   ├── zsh/               # Zsh設定
│   │   ├── .zshrc        # メインZsh設定ファイル
│   │   ├── aliases/      # エイリアス設定（分類別）
│   │   └── tools/        # 外部ツール設定
│   ├── yabai/             # Yabai（ウィンドウマネージャー）
│   ├── skhd/              # Skhd（キーボードショートカット）
│   ├── nvim/              # Neovim
│   ├── wezterm/           # WezTerm（ターミナル）
│   └── claude/            # Claude Code設定
```

## 🚀 セットアップ方法

### macOS完全セットアップ

Homebrew、必須パッケージ、Dotfilesを一括でセットアップします。

```bash
# リポジトリをクローン
git clone git@github.com:seesaw-monster/dotfiles.git ~/dotfiles
cd ~/dotfiles

# macOS完全セットアップを実行
./.bin/setup_mac.sh
```

### インストール後の設定

1. **Git個人情報を設定**
   ```bash
   # ~/.config/git/.gitconfig.local を編集
   vim ~/.config/git/.gitconfig.local

   # YOUR_NAME と YOUR_EMAIL を実際の値に置き換える
   ```

2. **シェルを再起動**
   ```bash
   exec $SHELL
   ```

3. **YabaiとSkhdのアクセシビリティ権限を設定**
   - システム設定 > プライバシーとセキュリティ > アクセシビリティ
   - yabaiとskhdにチェックを入れる

## 🔄 既存環境への適用

インストールスクリプトは既存の設定ファイルを自動的にバックアップします：
- バックアップ先: `~/.dotfiles_backup_YYYYMMDD_HHMMSS/`
