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
│   ├── ai-common/          # AIツール共通設定
│   │   └── commands/       # 共通カスタムコマンド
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
│   ├── opencode/          # OpenCode設定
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

## 🤖 MCP (Model Context Protocol) サーバー

Claude Codeで使用できるMCPサーバーの管理機能を提供します。

### インストール済みMCPサーバー

コアサーバー（デフォルトでインストール）：
- **serena**: コードベースのセマンティック解析
- **context7**: ライブラリの最新ドキュメント取得

オプションサーバー：
- **github**: GitHub リポジトリの操作（Issues、Pull Requests、ファイル取得など）
  - **注意**: コンテキスト使用量が増加するため、デフォルトではインストールされません
  - 通常の GitHub 操作には `gh` CLI を使用してください（下記参照）

### GitHub 操作について

#### gh CLI の使用（推奨）
通常の GitHub 操作には gh CLI を使用してください。コンテキスト圧縮を防ぎ、効率的に作業できます：

- `/issue-handling <番号>` - Issue の確認と対応
- `/make-pr <ブランチ>` - PR の作成
- `/review-handling <番号>` - レビューコメントへの対応

#### GitHub MCP の使用（オプション）
以下の場合のみ GitHub MCP サーバーを使用してください：
- 他のブランチの実装を参照したい場合
- 複数リポジトリにまたがる操作が必要な場合
- gh CLI では取得できない詳細な情報が必要な場合

### インストール方法

#### mise を使用する場合（推奨）

```bash
# コアMCPサーバーを一括インストール（GitHub は含まれません）
mise run install-mcp-servers

# 個別にインストール
mise run install-serena
mise run install-context7

# GitHub MCPをインストール（オプション、コンテキスト使用量が増加します）
mise run install-github

# インストール済みサーバーの確認
mise run list-mcp-servers

# GitHub MCPを削除
mise run remove-github-mcp

# 全サーバーの削除
mise run remove-mcp-servers
```

#### スクリプトを直接実行する場合

```bash
# 実行権限を付与（初回のみ）
chmod +x .config/claude/scripts/install-mcp-servers.sh

# 一括インストール実行
./.config/claude/scripts/install-mcp-servers.sh
```

### GitHub MCP サーバーの設定

GitHub MCP サーバー（リモート）を使用するには、GitHub Personal Access Token (PAT) の設定が必要です。

#### 1. トークンの作成

1. [GitHub Settings > Developer settings > Personal access tokens > Tokens (classic)](https://github.com/settings/tokens)
2. "Generate new token (classic)" をクリック
3. 必要な権限（scopes）を選択：
   - `repo`: プライベートリポジトリへのアクセス
   - `read:org`: Organization情報の読み取り
   - その他、使用する機能に応じて必要な権限を付与
4. トークンを生成し、安全な場所にコピー

#### 2. トークンの設定

環境変数 `GITHUB_PERSONAL_ACCESS_TOKEN` にトークンを設定：

```bash
# テンプレートから .zshrc.local を作成
cp ~/.config/zsh/.zshrc.local.template ~/.config/zsh/.zshrc.local

# トークンを設定（ghp_your_token_here を実際のトークンに置換）
vim ~/.config/zsh/.zshrc.local

# 設定を反映
source ~/.zshrc
```

#### 3. インストールと確認

```bash
# トークンが正しく設定されているか確認
echo $GITHUB_PERSONAL_ACCESS_TOKEN

# MCP サーバーのインストール
mise run install-github

# インストール確認
claude mcp list
```

#### セキュリティのベストプラクティス

- **最小権限の原則**: 必要最小限の権限のみを付与
- **トークンのローテーション**: 定期的にトークンを再生成
- **バージョン管理の除外**: トークンをGitにコミットしない（`.gitignore` に追加）
- **環境変数の使用**: 直接コードに埋め込まない
- **有効期限の設定**: トークン作成時に有効期限を設定することを推奨
