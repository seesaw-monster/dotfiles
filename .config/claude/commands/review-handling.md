PR #$ARGUMENTS に作成された comment, suggestion を精査し、必要であれば対応してください

## レビュー情報の取得方法
gh CLI を使って PR のレビュー情報を取得してください：

```bash
# PR の概要を取得
gh pr view $ARGUMENTS

# PR のコメントを取得
gh pr view $ARGUMENTS --comments

# PR の差分を確認
gh pr diff $ARGUMENTS
```

**注意**: コード上のレビューコメント（インラインコメント）は上記コマンドでは取得できません。
GitHub の Web UI で直接確認してください。

## 対応手順
1. 上記コマンドでレビュー内容を確認
2. 各コメント・suggestion に対して適切な対応を検討
3. 必要な修正をファイルに適用
4. 変更がある場合は git push まで実行

ファイルに変更を加えた場合は git push まで行なってください
