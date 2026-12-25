# Dotfiles

macOS環境の設定ファイル一元管理リポジトリ

## 🚀 セットアップ方法

### macOS完全セットアップ

Homebrew、必須パッケージ、Dotfilesを一括でセットアップします。

```bash
# リポジトリをクローン
git clone git@github.com:seesaw-monster/dotfiles.git ~/dotfiles
cd ~/dotfiles

# macOS完全セットアップを実行
./bin/setup_mac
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
   - `path.zsh`: PATH設定（`~/dotfiles/bin`、`~/go/bin` など）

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

## 🤖 Codex 設定

Codex の設定は `~/dotfiles/.config/codex` で管理します。  
`./bin/setup_mac` 実行時に `~/.codex` へシンボリックリンクされます。  
個人情報や履歴・キャッシュは `.config/codex/.gitignore` で除外しています。

## 🖥️ herdr（ターミナルマルチプレクサ）設定

herdr の設定は `~/dotfiles/.config/herdr` で管理します（`config.toml` と `scripts/`）。  
`./bin/setup_mac` 実行時に `~/.config/herdr` へシンボリックリンクされ、テーマ自動追従用の LaunchAgent も併せてセットアップされます。

Claude Code・Codex・OpenCode 向けの herdr 連携フック（`herdr-agent-state.*`）は herdr 自身が生成・管理するファイルのため追跡対象外です。`./bin/setup_mac` 実行時に `herdr integration install <claude|codex|opencode>` が自動実行され、各ツールのシンボリックリンク作成直後にセットアップされます。herdr が連携をアップデートした場合など、手動で再同期したいときは以下を実行してください：

```bash
herdr integration install claude
herdr integration install codex
herdr integration install opencode
```

### permission-highlight（権限待ちコマンドの強調）

`.config/herdr/local-plugins/permission-highlight` は自作の herdr プラグインです（Rex でも同じスクリプトで動きます）。Claude Code が `&&` や `;` でつながった複合コマンドの権限確認を出したとき、どの部分が確認対象かをポップアップで表示します。コマンドごとに別の色（青・オレンジ・紫…の順）が付き、確認対象のコマンドは濃い背景に白文字、それ以外は同系色の薄い背景に黒文字になります。文字色と背景色を両方指定しているので、ライト / ダークどちらのテーマでも読めます。

- Claude Code の `PermissionRequest` hook（`.config/claude/settings.json`）から `highlight.py hook` が呼ばれ、ポップアップを開きます。herdr では `herdr plugin pane open`、Rex ではフローティングレイヤー（`session.new_layer`）を使います。
- 判定は `settings.json` の `allow` / `ask` ルールとの簡易照合です（前方一致・ワイルドカード、読み取り専用コマンドの短いリスト）。Claude Code 本体の判定とは完全一致せず、`$(...)` の中身は対象外です。
- 一部だけが確認対象の複合コマンドのときだけ表示します。単一コマンドや全部が対象の場合は何も表示しません。
- 確認が来たペインを今見ていないときはポップアップを出しません。バックグラウンドの `highlight.py watch` がそのペインのフォーカスを監視し、移動してきた時点で表示します（承認済み・600秒経過・同じペインに新しい確認が来た場合は破棄）。
- ポップアップでは `y` で許可、`n` で拒否、`a` で「今後も許可」を選べます（Claude のダイアログから選択肢の番号を読み取り、そのキーを Claude のペインに送ります。「今後も許可」は選択肢があるときだけ表示）。閉じるのは `x` だけで、それ以外のキー（Esc・Enter・矢印を含む）は無視します。Claude 側で先に回答した場合は自動で閉じます。
- 使うマルチプレクサは Claude を動かしているペインの環境変数で自動判定します（`HERDR_ENV=1` なら herdr、なければ `REX_BLOCK` があれば Rex）。Rex ではプラグイン登録は不要で、hook だけで動きます。Rex のフォーカス判定は「そのセッションのアクティブなウィンドウで選択中か」までで、別のセッションを表示中かどうかは判別できません。
- デフォルトでは自動で閉じません。環境変数 `PERMISSION_HIGHLIGHT_TIMEOUT`（秒）を設定すると、その秒数で自動的に閉じます。
- `./bin/setup_mac` が `~/.config/herdr/local-plugins` へのリンクと `herdr plugin link` を行います。手動で登録する場合は以下です：

```bash
herdr plugin link ~/.config/herdr/local-plugins/permission-highlight
```

## 🤖 Claude Code hooks

### auto-mode-commands（Auto mode の実行コマンド一覧）

`.config/claude/hooks/auto-mode-commands.py` は、Auto mode で実行された Bash コマンドをターン終了時に一覧表示する hook です。`deny` / `ask` に追加したいコマンドを見つけやすくします。

- `PostToolUse`（matcher: `Bash`）の `log` が、`permission_mode` が `auto` のときだけコマンドを `~/.local/state/claude-auto-commands/<session_id>.jsonl`（ディレクトリ 0700・ファイル 0600）に追記します。
- `Stop` の `report` が、`&&` や `;` で分割して先頭トークン単位（`git push` のような `git`/`gh` 等はサブコマンドまで）で頻度順に集計し、`systemMessage` として表示します。表示後にログは削除されます。
- `settings.json` の `allow` ルールにマッチしないコマンドには `⚠` が付きます。読み取り専用の短いリスト（`ls` `cat` 等）と `$(...)` の中身は対象外です。
- 表示のみで、`settings.json` の自動編集は行いません。常に exit 0 で終了し、Claude Code の動作を妨げません。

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
- 編集内容を `docs/template/i-report.md` に保存（前日の作業の続きなどを次回に引き継ぐため）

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
- `/review-diff-code` - ステージング前(未ステージ)の差分を `.coderabbit.yaml` に基づいてローカルレビュー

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
