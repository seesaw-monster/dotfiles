# 自動更新ファイル
以下のファイルは必要に応じて更新して下さい

- README.md, CLAUDE.md: ファイルの変更に合わせて、必要があれば修正してください

# 日本語出力について
以下の項目については日本語で出力してください
指定されていないものについては英語で出力するようにしてください

- 実行中のメッセージ
- コメント: コード中のコメント

# コーディング規約

## コメント
- コード中のコメントにIssue番号を含めないでください
- Issue番号は git commit メッセージや PR の説明に記載してください

## npm/npx の使用ポリシー

### 原則
- **npm**や**npx**を使用してパッケージをインストール・実行する場合は、**必ずユーザーに事前確認を取ること**
- これは、サプライチェーン攻撃のリスクを軽減するための重要なセキュリティ対策です

### 適用範囲
- 直接的なインストール: `npm install`, `npm i -g`
- npx経由の実行: `npx <package>`（内部的にダウンロード・実行される）
- package.jsonへの依存関係追加
- MCPサーバーなど、バックグラウンドで動作するツールのインストール

### 確認時に提供すべき情報
1. パッケージ名とバージョン
2. 用途・目的
3. 公式リポジトリやドキュメントのURL
4. セキュリティ上の注意点（既知の脆弱性など）

### 例外
- 既にCLAUDE.mdやREADME.mdに明記されているパッケージ
- ユーザーが明示的に指定したパッケージ

# MCP (Model Context Protocol) サーバー
現在設定されている MCP サーバーとその用途：

## context7
- ライブラリの最新ドキュメントを取得
- プログラミング時の正確なAPIリファレンス確認

## serena
- コードベースのセマンティック解析
- 効率的なコード検索・編集・理解

## github（オプション）
- GitHub リポジトリの操作（Issues、Pull Requests、ファイル取得など）
- GitHub API を通じたリポジトリ管理の自動化
- **注意**: コンテキスト使用量が増加するため、デフォルトではインストールされません
- 通常の GitHub 操作には gh CLI を使用してください（下記参照）

# GitHub 操作について

## gh CLI の使用（推奨）
通常の GitHub 操作には gh CLI を使用してください。コンテキスト圧縮を防ぎ、効率的に作業できます：

- `/issue-handling <番号>` - Issue の確認と対応（`gh issue view` を使用）
- `/make-pr <ブランチ>` - PR の作成（`gh pr create` を使用）
- `/review-handling <番号>` - レビューコメントへの対応（`gh pr view` を使用）

## GitHub MCP の使用（オプション）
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

# MCP サーバー管理

## インストール

### mise を使用する場合（推奨）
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

### スクリプトを直接実行する場合
```bash
# 実行権限を付与（初回のみ）
chmod +x scripts/install-mcp-servers.sh

# 一括インストール実行
./scripts/install-mcp-servers.sh
```

### 手動インストール

**重要**: サプライチェーン攻撃対策のため、npmパッケージは**必ずバージョンを固定**してインストールしてください。

```bash
# Serena MCP サーバー
claude mcp add serena -s user -- uvx --from git+https://github.com/oraios/serena serena-mcp-server --context ide-assistant --project $(pwd)

# Context7 MCP サーバー（バージョン固定推奨）
claude mcp add context7 -s user -- npx -y @upstash/context7-mcp@1.0.16

# GitHub MCP サーバー（リモート）
claude mcp add --transport http github -s user https://api.githubcopilot.com/mcp -H "Authorization: Bearer $GITHUB_PERSONAL_ACCESS_TOKEN"
```

最新バージョンの確認：
```bash
npm view @upstash/context7-mcp version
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

## サプライチェーン攻撃対策

### 背景

npmエコシステムでは、サプライチェーン攻撃（悪意のあるコードがパッケージに混入する攻撃）が深刻な脅威となっています。2024年の[Shai-Hulud 2.0攻撃](https://www.wiz.io/blog/shai-hulud-2-0-ongoing-supply-chain-attack)では、700以上のnpmパッケージが侵害され、25,000以上のリポジトリに影響を与えました。

**主なリスク**:
- 侵害されたパッケージの自動ダウンロード・実行
- preinstall/postinstallスクリプトでの悪意あるコード実行
- 認証情報（GitHub tokens、AWS/GCP/Azure credentials）の窃取
- CI/CD環境への影響

### 対策

#### 1. バージョン固定（最重要）

`@latest` タグや未指定のバージョンは使用せず、**必ず具体的なバージョンを指定**してください：

```bash
# ❌ 危険：最新版が自動ダウンロードされる
npx @upstash/context7-mcp@latest

# ✅ 安全：バージョン固定
npx @upstash/context7-mcp@1.0.16
```

#### 2. バージョン更新時の確認

新しいバージョンに更新する際は、以下を確認してください：

```bash
# 1. 最新バージョンを確認
npm view @upstash/context7-mcp version

# 2. パッケージのリリースノートとセキュリティアラートを確認
npm info @upstash/context7-mcp

# 3. 公式リポジトリやセキュリティ情報源で異常がないか確認
# - GitHub Advisories
# - npm Security Advisories
```

#### 3. 定期的な監査

```bash
# npmキャッシュのクリア（侵害されたパッケージを削除）
npm cache clean --force

# インストール済みパッケージの確認
claude mcp list

# 認証情報のローテーション（侵害が疑われる場合）
# - GitHub Personal Access Token
# - AWS/GCP/Azure credentials
```

#### 4. CI/CD環境での制限

- ライフサイクルスクリプト（preinstall/postinstall）の実行を制限
- ネットワークアクセスの制限
- 最小権限の原則に基づく認証情報の管理

### 現在の対策状況

このリポジトリでは以下の対策を実施しています：

- ✅ `install-mcp-servers.sh` でバージョン固定
- ✅ 手動インストール手順でバージョン固定を推奨
- ✅ バージョン確認コマンドの文書化
- ✅ セキュリティベストプラクティスの文書化

### 参考資料

- [Wiz: Shai-Hulud 2.0 - Ongoing Supply Chain Attack](https://www.wiz.io/blog/shai-hulud-2-0-ongoing-supply-chain-attack)
- [npm Security Best Practices](https://docs.npmjs.com/about-security-best-practices)
- [GitHub Security Advisories](https://github.com/advisories)
