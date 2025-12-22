ブランチ $ARGUMENTS に対する PR を作成して

## PR作成方法
gh CLI を使って PR を作成してください：
```bash
# PR を作成（タイトルと本文を指定）
gh pr create --base $ARGUMENTS --title "PRタイトル" --body "PR本文"

# ドラフト PR として作成する場合
gh pr create --base $ARGUMENTS --draft --title "PRタイトル" --body "PR本文"
```

## 注意事項
- 変更内容を確認してから PR を作成してください
- コミットがプッシュされていることを確認してください
- PR 本文には変更の要約とテスト計画を含めてください
