GitHub MCP サーバーを無効化します

## 無効化手順
1. 以下のコマンドを実行して GitHub MCP サーバーを削除：
```bash
mise run remove-github-mcp
```

2. Claude Code を再起動して変更を反映

## 無効化後の GitHub 操作
通常の GitHub 操作には gh CLI を使用してください：

- `/issue-handling <番号>` - Issue の確認と対応
- `/make-pr <ブランチ>` - PR の作成
- `/review-handling <番号>` - レビューコメントへの対応

## 再度有効化したい場合
`/enable-github-mcp` を実行してください
