# 自動更新ファイル
以下のファイルは必要に応じて更新して下さい

- README.md, CLAUDE.md: ファイルの変更に合わせて、必要があれば修正してください
- .architecture-decisions/****.md: 変更内容について、新規実装や改修があった場合はarchitecture-decisions ディレクトリにマークダウンファイルでその内容を記述してください

# 日本語出力について
以下の項目については日本語で出力してください
指定されていないものについては英語で出力するようにしてください

- 実行中のメッセージ
- コメント: コード中のコメント
- git 操作: commit, PR 等のメッセージ
- markdown ファイル

# コーディング規約

## コメント
- コード中のコメントにIssue番号を含めないでください
- Issue番号は git commit メッセージや PR の説明に記載してください

# MCP (Model Context Protocol) サーバー
現在設定されている MCP サーバーとその用途：

## context7
- ライブラリの最新ドキュメントを取得
- プログラミング時の正確なAPIリファレンス確認

## playwright
- ブラウザ自動化とテスト
- Web アプリケーションの動作確認

## serena
- コードベースのセマンティック解析
- 効率的なコード検索・編集・理解

## github
- GitHub リポジトリの操作（Issues、Pull Requests、ファイル取得など）
- GitHub API を通じたリポジトリ管理の自動化

# MCP サーバー管理

## インストール

### mise を使用する場合（推奨）
```bash
# 全てのMCPサーバーを一括インストール
mise run install-mcp-servers

# 個別にインストール
mise run install-playwright
mise run install-serena
mise run install-context7
mise run install-github

# インストール済みサーバーの確認
mise run list-mcp-servers

# 全サーバーの削除
mise run remove-mcp-servers
```

### スクリプトを直接実行する場合
```bash
# 実行権限を付与（初回のみ）
chmod +x scripts/install-mcp-servers.sh

# 一括インストール実行
./scripts/install-mcp-servers.sh
```

### 手動インストール
```bash
# Playwright MCP サーバー
claude mcp add playwright -s user -- npx @playwright/mcp@latest

# Serena MCP サーバー
claude mcp add serena -s user -- uvx --from git+https://github.com/oraios/serena serena-mcp-server --context ide-assistant --project $(pwd)

# Context7 MCP サーバー
claude mcp add context7 -s user -- npx -y @upstash/context7-mcp

# GitHub MCP サーバー（リモート）
claude mcp add --transport http github -s user https://api.githubcopilot.com/mcp -H "Authorization: Bearer $GITHUB_PERSONAL_ACCESS_TOKEN"
```

## 管理コマンド
```bash
# インストール済みサーバーの一覧表示
claude mcp list

# 特定サーバーの詳細確認
claude mcp get <server-name>

# サーバーの削除
claude mcp remove <server-name> -s user
```

## 設定

### Serena
Webブラウザの自動起動を無効にする場合：
```bash
# ~/.serena/serena_config.yml で以下を設定
web_dashboard_open_on_launch: false
```

### GitHub
GitHub MCP サーバー（リモート）を使用するには、GitHub Personal Access Token (PAT) の設定が必要です。

#### トークンの作成手順
1. [GitHub Settings > Developer settings > Personal access tokens > Tokens (classic)](https://github.com/settings/tokens)
2. "Generate new token (classic)" をクリック
3. 必要な権限（scopes）を選択：
   - `repo`: プライベートリポジトリへのアクセス
   - `read:org`: Organization情報の読み取り
   - その他、使用する機能に応じて必要な権限を付与
4. トークンを生成し、安全な場所にコピー

#### トークンの設定
環境変数 `GITHUB_PERSONAL_ACCESS_TOKEN` にトークンを設定：

```bash
# テンプレートから .zshrc.local を作成
cp ~/.config/zsh/.zshrc.local.template ~/.config/zsh/.zshrc.local

# トークンを設定（ghp_your_token_here を実際のトークンに置換）
vim ~/.config/zsh/.zshrc.local

# 設定を反映
source ~/.zshrc
```

**注意**: `.zshrc.local` は `.gitignore` で除外されており、Git管理されません。トークンなどの秘密情報を安全に管理できます。

#### 設定の確認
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
- **バージョン管理の除外**: トークンをGitにコミットしない（`.zshrc.local` は `.gitignore` で除外済み）
- **環境変数の使用**: 直接コードに埋め込まない
- **有効期限の設定**: トークン作成時に有効期限を設定することを推奨
