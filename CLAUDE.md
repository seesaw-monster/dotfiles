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
├── etc/
│   └── mac/                  # macOS システム設定
│       └── defaults.sh       # defaults コマンド設定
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
│   │   ├── init.lua          # エントリーポイント
│   │   ├── lua/
│   │   │   ├── config/       # 基本設定（base, autocmd, keymaps）
│   │   │   └── plugins/      # プラグイン設定（カテゴリー別）
│   │   │       ├── colorscheme/  # カラースキーム（macOS自動切り替え）
│   │   │       ├── ui/           # UI関連（lualine, devicons, indentLine）
│   │   │       ├── editor/       # エディタ機能（treesitter, autopairs, commentary）
│   │   │       ├── filer/        # ファイラー（vim-fern）
│   │   │       ├── lsp/          # LSP（mason, lspconfig, cmp）
│   │   │       ├── ai/           # AI（Copilot, CopilotChat）
│   │   │       ├── debug/        # デバッガー（DAP）
│   │   │       ├── preview/      # プレビュー（bufpreview）
│   │   │       └── utils/        # ユーティリティ（plenary, maketable）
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
# コアMCPサーバーを一括インストール（GitHub は含まれません）
mise run install-mcp-servers

# 個別インストール
mise run install-serena
mise run install-context7

# GitHub MCPをインストール（オプション、コンテキスト使用量が増加します）
mise run install-github

# インストール済みサーバー確認
mise run list-mcp-servers

# GitHub MCPを削除
mise run remove-github-mcp

# 全サーバー削除
mise run remove-mcp-servers
```

### スクリプトを直接実行
```bash
chmod +x scripts/install-mcp-servers.sh
./scripts/install-mcp-servers.sh
```

## GitHub 操作について

### gh CLI の使用（推奨）
通常の GitHub 操作には gh CLI を使用してください。コンテキスト圧縮を防ぎ、効率的に作業できます：

- `/issue-handling <番号>` - Issue の確認と対応（`gh issue view` を使用）
- `/make-pr <ブランチ>` - PR の作成（`gh pr create` を使用）
- `/review-handling <番号>` - レビューコメントへの対応（`gh pr view` を使用）

### GitHub MCP の使用（オプション）
以下の場合のみ GitHub MCP サーバーを使用してください：
- 他のブランチの実装を参照したい場合
- 複数リポジトリにまたがる操作が必要な場合
- gh CLI では取得できない詳細な情報が必要な場合

```bash
# 有効化
/enable-github-mcp
# 指示に従って mise run install-github を実行し、Claude Code を再起動

# 無効化
/disable-github-mcp
# 指示に従って mise run remove-github-mcp を実行し、Claude Code を再起動
```

## macOS システム設定

OS 固有の設定は `etc/` ディレクトリで管理。

### defaults.sh
macOS の `defaults` コマンドを使用してシステム設定を適用。

**実行**:
- `setup_mac` 実行時に自動適用
- 単独実行: `~/dotfiles/etc/mac/defaults.sh`

**設定内容**:
- Finder: 隠しファイル表示

**カスタマイズ**:
`apply_default` 関数で新しい設定を追加可能。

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

### `/command-explain`
```bash
/command-explain <command>
```
指定されたコマンドについて日本語で解説。オプションの意味や実行結果の予想も含む。

### `/enable-github-mcp`
```bash
/enable-github-mcp
```
GitHub MCPサーバーの有効化手順を表示。他のブランチの実装参照など、gh CLIでは対応できない場合に使用。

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

## Neovim設定アーキテクチャ

### ディレクトリ構造

```
.config/nvim/
├── init.lua                  # エントリーポイント（lazy.nvim自動読み込み）
├── lua/
│   ├── config/               # 基本設定・汎用設定
│   │   ├── base.lua         # Vimの基本設定（エンコーディング、ビジュアル、検索など）
│   │   ├── autocmd.lua      # 自動コマンド
│   │   └── keymaps.lua      # プラグインに依存しないキーマップ
│   │
│   └── plugins/              # プラグイン設定（lazy.nvim自動読み込み）
│       ├── colorscheme/
│       │   └── auto-switcher.lua  # macOSダークモード自動切り替え
│       ├── ui/
│       │   ├── indent-line.lua    # indentLine
│       │   ├── devicons.lua       # nvim-web-devicons
│       │   └── lualine.lua        # lualine.nvim
│       ├── editor/
│       │   ├── commentary.lua     # vim-commentary
│       │   ├── autopairs.lua      # nvim-autopairs
│       │   ├── accelerated-jk.lua # accelerated-jk.nvim
│       │   ├── treesitter.lua     # nvim-treesitter
│       │   └── ufo.lua            # nvim-ufo (code folding)
│       ├── filer/
│       │   └── fern.lua           # vim-fern
│       ├── lsp/
│       │   ├── mason.lua          # Mason + mason-lspconfig
│       │   ├── lspconfig.lua      # nvim-lspconfig
│       │   ├── cmp.lua            # nvim-cmp
│       │   └── luasnip.lua        # LuaSnip
│       ├── ai/
│       │   ├── copilot.lua        # copilot.vim
│       │   └── copilot-chat.lua   # CopilotChat.nvim
│       ├── debug/
│       │   ├── dap.lua            # nvim-dap
│       │   ├── dap-ui.lua         # nvim-dap-ui
│       │   └── dap-python.lua     # nvim-dap-python
│       ├── preview/
│       │   ├── denops.lua         # denops.vim
│       │   └── bufpreview.lua     # bufpreview.vim
│       └── utils/
│           ├── plenary.lua        # plenary.nvim
│           └── maketable.lua      # vim-maketable
```

### 設計原則

1. **1プラグイン = 1ファイル**: 各プラグインの設定は独立したファイルに分離
2. **カテゴリー別ディレクトリ**: 機能別にディレクトリを分けて整理
3. **lazy.nvim自動読み込み**: `init.lua` で各カテゴリーを `import` して自動読み込み
4. **キーマップの集約**: プラグイン設定ファイル内にキーマップも含める

### プラグイン設定ファイルの構造

各プラグイン設定ファイルは以下の形式：

```lua
return {
  "author/plugin-name",
  dependencies = { ... },
  lazy = true/false,
  event/ft/keys = { ... },
  config = function()
    -- プラグイン設定
    -- キーマップ
  end,
}
```

### プラグイン追加手順

1. 該当カテゴリーのディレクトリに新規ファイル作成
   - 例: `lua/plugins/editor/new-plugin.lua`
2. 上記形式でプラグイン設定を記述
3. Neovimを再起動すると自動的に読み込まれる

### 設定変更時の注意

- **基本設定の変更**: `lua/config/` 内のファイルを編集
- **プラグイン設定の変更**: `lua/plugins/` 内の該当ファイルを編集
- **新規カテゴリー追加**: `init.lua` に `{ import = "plugins.新カテゴリー" }` を追加

### 主要キーマップ

#### ファイラー（vim-fern）
- `<C-n>`: ファイルツリー表示・非表示

#### LSP
- `gd`: 定義ジャンプ
- `K`: ホバー情報表示
- `gr`: 参照一覧
- `<C-k>`: シグネチャヘルプ

#### LSP補完（nvim-cmp）
- `<C-p>`: 前項選択
- `<C-n>`: 次項選択
- `<C-l>`: 確定

#### Copilot Chat
- `<C-p>`: クイックチャット
- `<C-q>`: Copilot Chat開く
- `<leader>ce/cr/cf/co/cd/ct/cco/cs`: 各種プロンプト

#### デバッガー（DAP）
- `<F5>`: 実行/継続
- `<F10>`: ステップオーバー
- `<F11>`: ステップイン
- `<F12>`: ステップアウト
- `<leader>b`: ブレークポイント切り替え
- `<leader>d`: DAP UI切り替え

#### コード折りたたみ（nvim-ufo）
- `zR`: 全て展開
- `zM`: 全て折りたたむ
- `zp`: 折りたたみプレビュー表示
- `za`: カーソル位置でトグル（Vim標準）
- `zo`: カーソル位置で開く（Vim標準）
- `zc`: カーソル位置で閉じる（Vim標準）

### キーマップ競合について

現状、以下のキー競合があります（後から読み込まれた設定が優先）：

| キー | 用途 | 定義場所 |
|------|------|---------|
| `<C-l>` | 検索ハイライト解除 → **LSP補完確定**（優先） | `config/base.lua` → `plugins/lsp/cmp.lua` |
| `<C-p>` | **Copilot Chat**（優先） → LSP前項選択 | `plugins/ai/copilot-chat.lua` → `plugins/lsp/cmp.lua` |

競合は意図的に許容しています。必要に応じて設定を変更してください。
