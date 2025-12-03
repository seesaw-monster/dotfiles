# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## リポジトリ概要

macOS環境の設定ファイル（dotfiles）を一元管理するリポジトリ。Git、Zsh、Neovim、WezTerm、Yabai、Skhdなどの設定と、自動セットアップスクリプトを含む。

## プロジェクト構造

```
dotfiles/
├── .bin/
│   ├── setup_mac             # macOS完全セットアップスクリプト
│   └── i-report              # 業務用朝の作業報告自動生成
├── Brewfile                  # Homebrewパッケージ管理ファイル
├── .config/
│   ├── git/                  # Git設定
│   │   ├── .gitconfig       # メイン設定（シンボリックリンク用）
│   │   ├── .gitconfig.local.template  # 個人情報テンプレート
│   │   └── ignore           # グローバルignoreファイル
│   ├── zsh/                  # Zsh設定
│   │   ├── .zprofile        # ログイン時設定（Homebrew初期化）
│   │   ├── .zshrc           # メイン設定ファイル
│   │   ├── path.zsh         # PATH設定専用ファイル
│   │   ├── aliases/         # エイリアス設定（git.zsh, shell.zsh, tools.zsh）
│   │   └── tools/           # 外部ツール設定（atcoder.zsh, completion.zsh, fzf.zsh, utils.zsh, zoxide.zsh）
│   ├── nvim/                 # Neovim設定
│   ├── wezterm/              # WezTermターミナル設定
│   ├── kiro/                 # Kiro設定
│   │   ├── argv.json         # Kiro起動オプション設定
│   │   └── extensions/       # Kiro拡張機能設定
│   │       └── extensions.json
│   ├── yabai/                # Yabaiウィンドウマネージャー設定
│   ├── skhd/                 # Skhdキーボードショートカット設定
│   ├── mise/                 # mise タスク管理設定
│   │   ├── config.toml       # 汎用タスク定義
│   │   └── config.local.toml.template  # 個人設定テンプレート
│   └── claude/               # Claude Code設定
│       ├── CLAUDE.md         # グローバルClaude設定（~/.claude/にシンボリックリンク）
│       ├── mise.toml         # MCPサーバー管理タスク定義
│       ├── scripts/          # 管理スクリプト
│       └── commands/         # カスタムスラッシュコマンド
└── README.md                 # セットアップドキュメント
```

## 重要な原則

### シンボリックリンク管理
- このリポジトリの設定ファイルは、ホームディレクトリにシンボリックリンクとして配置される
- セットアップスクリプトは既存ファイルを `~/.dotfiles_backup_YYYYMMDD_HHMMSS/` に自動バックアップ
- 設定変更時は、リポジトリ内のファイルを直接編集すること（シンボリックリンク経由で反映される）

### 個人情報の取り扱い
- `.gitconfig.local` は `.gitignore` で除外されており、個人情報（名前・メールアドレス）を含む
- `config.local.toml` は `.gitignore` で除外されており、個人/会社固有のタスクを含む
- `docs/template/i-report.md` は `.gitignore` で除外されており、個人情報（名前）を含む
- テンプレートファイル（`.gitconfig.local.template`、`config.local.toml.template`、`i-report.md.template`）から生成し、実際の値を設定する
- その他の認証情報や個人情報も同様に `.gitignore` で除外すること

## セットアップコマンド

### 初回セットアップ（新規macOS環境）
```bash
# リポジトリをクローン
git clone git@github.com:seesaw-monster/dotfiles.git ~/dotfiles
cd ~/dotfiles

# 完全セットアップを実行（Homebrew + パッケージ + Dotfiles）
./.bin/setup_mac

# Git個人情報を設定
vim ~/.config/git/.gitconfig.local

# i-reportテンプレートを設定
cp ~/dotfiles/docs/template/i-report.md.template ~/dotfiles/docs/template/i-report.md
vim ~/dotfiles/docs/template/i-report.md  # YOUR_NAMEを実際の名前に置き換え

# シェルを再起動（.zprofileが読み込まれ、PATHが設定される）
exec $SHELL
```

**注意**: 環境設定は以下のファイルで管理されています：
- `.zprofile`: Homebrew初期化（Apple Silicon/Intel自動判定）
- `path.zsh`: PATH設定（`~/dotfiles/.bin`、`~/go/bin` など）

### 既存環境への適用
```bash
# setup_mac を実行すると、既存設定は自動的にバックアップされる
./.bin/setup_mac
```

## MCP サーバー管理

### mise を使用したインストール（推奨）
```bash
# 全MCPサーバーを一括インストール
mise run install-mcp-servers

# 個別インストール
mise run install-playwright
mise run install-serena
mise run install-context7

# インストール済みサーバー確認
mise run list-mcp-servers

# 全サーバー削除
mise run remove-mcp-servers
```

### スクリプトを直接実行
```bash
chmod +x scripts/install-mcp-servers.sh
./scripts/install-mcp-servers.sh
```

## ユーティリティスクリプト

### i-report - 業務用朝の作業報告自動生成
```bash
# 実行
~/dotfiles/.bin/i-report

# または、PATHに追加している場合
i-report
```

**機能**:
- `docs/template/i-report.md` を読み込み
- `YYYY/MM/DD` を今日の日付に自動置換
- 結果をクリップボードにコピー

**初回セットアップ**:
```bash
# テンプレートから個人用ファイルを作成
cp ~/dotfiles/docs/template/i-report.md.template ~/dotfiles/docs/template/i-report.md
# YOUR_NAMEを実際の名前に置き換え
vim ~/dotfiles/docs/template/i-report.md
```

## カスタムスラッシュコマンド

### `/make-pr`
```bash
/make-pr <branch-name>
```
指定ブランチに対するPRを作成。

### `/issue-handling`
```bash
/issue-handling <issue-number>
```
新しいブランチを作成してIssueに取り組む。GitHub上の画像リンクがあれば `gh-asset` を使ってダウンロード。

### `/review-handling`
```bash
/review-handling <pr-number>
```
PR上のコメント・suggestionを精査して対応。変更があれば `git push` まで実行。

## インストールされるパッケージ

セットアップスクリプトは `Brewfile` から以下のパッケージを自動インストールします：

### 基本的な開発ツール
- **git**: バージョン管理システム
- **neovim**: テキストエディタ
- **mise**: タスク管理・環境管理ツール

### シェル関連
- **zsh**: シェル
- **zplug**: Zshプラグインマネージャー

### シェル強化ツール
- **fzf**: ファジーファインダー（ファイル・コマンド履歴検索、プレビューウィンドウ付き）
- **zoxide**: スマートcd代替（よく使うディレクトリへの高速移動）
- **bat**: cat代替（シンタックスハイライト付きファイル表示、fzfのプレビューで使用）

### ウィンドウマネージャー
- **yabai**: タイリングウィンドウマネージャー
- **skhd**: キーボードショートカットデーモン

### ターミナル
- **wezterm**: GPUアクセラレーション対応ターミナル

パッケージの追加は `Brewfile` を編集してから `brew bundle --file=~/dotfiles/Brewfile` を実行。

## アーキテクチャ

### セットアップスクリプト（`.bin/setup_mac`）
- 冪等性を保証：複数回実行しても安全
- バックアップ機能：既存設定を `$BACKUP_DIR` に自動保存
- **Brewfile連携**: `brew bundle` でパッケージを一括インストール
- Homebrewのインストールチェックと自動インストール
- Apple Siliconの自動検出とPATH設定
- エラーハンドリング：`set -e` で途中失敗時に停止

### Zsh設定の分離アーキテクチャ
- `.zprofile`: ログイン時設定（Homebrew初期化）
- `.zshrc`: メインエントリーポイント（プラグイン、エイリアス、各種設定の読み込み）
- `path.zsh`: PATH設定専用（ログイン/非ログインシェル両対応）
- `aliases/`: 機能別にエイリアスを分割（git、shell、tools）
- `tools/`: 外部ツールごとの設定を分離
  - `fzf.zsh`: fzf設定（プレビューウィンドウ、配色、カスタム関数 `fzi`, `fcd`）
  - `zoxide.zsh`: zoxide設定
  - `atcoder.zsh`, `completion.zsh`, `utils.zsh`: その他ツール設定
- 分離により、各機能の有効/無効が容易
- `path.zsh` で `~/dotfiles/.bin` をPATHに追加することで、スクリプトが全環境で実行可能

### Git設定の階層化
1. `.gitconfig`: 共有可能な一般設定
2. `.gitconfig.local`: 個人情報（gitignore除外）
3. `ignore`: グローバルignoreルール

`.gitconfig` から `.gitconfig.local` をインクルードすることで、個人情報の分離を実現。

### mise設定の階層化
1. `config.toml`: 汎用的なタスク定義（yabai、devcontainer など）
2. `config.local.toml`: 個人/会社固有のタスク（gitignore除外）

Git設定と同様のパターンで、汎用設定と個人設定を分離。

## 日本語出力ルール

以下の項目は日本語で出力：
- 実行中のメッセージ
- markdownファイル

それ以外（コード、コメント、英語が自然な箇所）は英語で出力。

## コーディング規約

### コメント
- コード中のコメントにIssue番号を含めない
- Issue番号は git commit メッセージや PR の説明に記載

### npm/npx の使用ポリシー

**原則**: **npm**や**npx**を使用してパッケージをインストール・実行する場合は、**必ずユーザーに事前確認を取ること**

これは、サプライチェーン攻撃のリスクを軽減するための重要なセキュリティ対策です。

**適用範囲**:
- 直接的なインストール: `npm install`, `npm i -g`
- npx経由の実行: `npx <package>`（内部的にダウンロード・実行される）
- package.jsonへの依存関係追加
- MCPサーバーなど、バックグラウンドで動作するツールのインストール

**確認時に提供すべき情報**:
1. パッケージ名とバージョン
2. 用途・目的
3. 公式リポジトリやドキュメントのURL
4. セキュリティ上の注意点（既知の脆弱性など）

**例外**:
- 既にCLAUDE.mdやREADME.mdに明記されているパッケージ
- ユーザーが明示的に指定したパッケージ

### 自動更新ファイル
変更時に必要に応じて更新：
- `README.md`
- `CLAUDE.md`
- `.architecture-decisions/*.md`: 新規実装や改修の記録
