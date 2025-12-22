GitHub MCP サーバーを有効化します

## 用途
以下のような場合に GitHub MCP サーバーを有効化してください：
- 他のブランチの実装を参照したい場合
- 複数リポジトリにまたがる操作が必要な場合
- gh CLI では取得できない詳細な情報が必要な場合

## 有効化手順
1. 以下のコマンドを実行して GitHub MCP サーバーをインストール：
```bash
mise run install-github
```

2. Claude Code を再起動して MCP サーバーを読み込む

## 注意事項
- GitHub MCP サーバーは多くのツールをコンテキストに読み込むため、コンテキスト使用量が増加します
- 通常の GitHub 操作（Issue 参照、PR 作成、レビュー対応）は gh CLI で十分です
- 使用後は `/disable-github-mcp` で無効化できます
