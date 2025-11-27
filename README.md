# Dotfiles

macOS環境の設定ファイル一元管理リポジトリ

## 📁 構成

```
dotfiles/
├── .gitignore              # 認証情報・個人情報の除外設定
├── README.md               # このファイル
├── Brewfile                # Homebrewパッケージ管理ファイル
├── .bin/                   # 実行可能スクリプト
│   ├── setup_mac          # macOS完全セットアップスクリプト
│   └── i-report           # 業務用作業報告自動生成
├── .config/                # アプリケーション設定
│   ├── git/               # Git設定
│   │   ├── .gitconfig    # Git設定ファイル（個人情報なし）
│   │   ├── .gitconfig.local.template  # 個人情報設定テンプレート
│   │   └── ignore        # グローバルignoreファイル
│   ├── zsh/               # Zsh設定
│   │   ├── .zprofile     # ログイン時設定（Homebrew初期化）
│   │   ├── .zshrc        # メインZsh設定ファイル
│   │   ├── path.zsh      # PATH設定専用ファイル
│   │   ├── aliases/      # エイリアス設定（分類別）
│   │   └── tools/        # 外部ツール設定
│   ├── yabai/             # Yabai（ウィンドウマネージャー）
│   ├── skhd/              # Skhd（キーボードショートカット）
│   ├── nvim/              # Neovim
│   ├── wezterm/           # WezTerm（ターミナル）
│   ├── kiro/              # Kiro（エディタ）
│   ├── mise/              # mise タスク管理設定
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
./.bin/setup_mac
```

### インストール後の設定

1. **Git個人情報を設定**
   ```bash
   # ~/.config/git/.gitconfig.local を編集
   vim ~/.config/git/.gitconfig.local

   # YOUR_NAME と YOUR_EMAIL を実際の値に置き換える
   ```

2. **i-reportテンプレートを設定（業務用作業報告を使用する場合）**
   ```bash
   # テンプレートから個人用ファイルを作成
   cp ~/dotfiles/docs/template/i-report.md.template ~/dotfiles/docs/template/i-report.md

   # YOUR_NAMEを実際の名前に置き換え
   vim ~/dotfiles/docs/template/i-report.md
   ```

3. **シェルを再起動**
   ```bash
   exec $SHELL
   ```

   環境設定が以下のファイルから読み込まれます：
   - `.zprofile`: Homebrew初期化（Apple Silicon/Intel自動判定）
   - `path.zsh`: PATH設定（`~/dotfiles/.bin`、`~/go/bin` など）

4. **YabaiとSkhdのアクセシビリティ権限を設定**
   - システム設定 > プライバシーとセキュリティ > アクセシビリティ
   - yabaiとskhdにチェックを入れる

## 📦 インストールされるパッケージ

セットアップスクリプトは `Brewfile` から以下のパッケージを自動インストールします。

### 基本的な開発ツール
- **git**: バージョン管理システム
- **neovim**: テキストエディタ
- **mise**: タスク管理・環境管理ツール

### シェル関連
- **zsh**: シェル
- **zplug**: Zshプラグインマネージャー

### シェル強化ツール
- **fzf**: ファジーファインダー（ファイル・コマンド履歴検索）
- **zoxide**: スマートcd代替（よく使うディレクトリへの高速移動）
- **bat**: cat代替（シンタックスハイライト付きファイル表示）

### ウィンドウマネージャー
- **yabai**: タイリングウィンドウマネージャー
- **skhd**: キーボードショートカットデーモン

### ターミナル
- **wezterm**: GPUアクセラレーション対応ターミナル

### パッケージの追加・管理

パッケージを追加したい場合は、`Brewfile` を編集してから再度インストールを実行します：

```bash
# Brewfile を編集
vim ~/dotfiles/Brewfile

# パッケージを追加インストール
brew bundle --file=~/dotfiles/Brewfile
```

## 🔄 既存環境への適用

インストールスクリプトは既存の設定ファイルを自動的にバックアップします：
- バックアップ先: `~/.dotfiles_backup_YYYYMMDD_HHMMSS/`

## 🛠️ ユーティリティスクリプト

### i-report.sh - 業務用作業報告自動生成

朝の業務報告を自動生成してクリップボードにコピーします。

```bash
# シェル再起動後、どこからでも実行可能
i-report
```

**機能**:
- `docs/template/i-report.md` を読み込み
- `YYYY/MM/DD` を今日の日付に自動置換
- 結果をクリップボードにコピー
- ペースト（Cmd+V）で使用可能

**初回セットアップ**（上記「インストール後の設定」を参照）:
```bash
cp ~/dotfiles/docs/template/i-report.md.template ~/dotfiles/docs/template/i-report.md
vim ~/dotfiles/docs/template/i-report.md  # YOUR_NAMEを実際の名前に置き換え
```
