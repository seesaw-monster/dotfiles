新しくブランチを作成して、Issue #$ARGUMENTS に取り組んでください

## Issue情報の取得方法
gh CLI を使って Issue の情報を取得してください：
```bash
# Issue の詳細を取得
gh issue view $ARGUMENTS

# コメントも含めて取得
gh issue view $ARGUMENTS --comments
```

## 画像のダウンロード
GitHub 上に画像リンクがある場合は gh-asset を使って画像をダウンロードしてから計画を立ててください
- ディレクトリ `.claude/local/assets` が存在するか確認
- `gh-asset download <asset_id> .claude/local/assets`
- 参考: https://github.com/YuitoSato/gh-asset

実装で曖昧な箇所があればユーザーに回答を要求してください

git add, commit 操作は不要です
