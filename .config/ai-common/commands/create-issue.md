---
description: Create a GitHub Issue interactively. Detects the project language from README.md and writes the issue body in that language.
argument-hint: [brief description or idea]
---

# /create-issue — GitHub Issue の作成

## Step 0: 引数の確認

`$ARGUMENTS` が指定されている場合は、タイトルや概要のヒントとして利用する。

## Step 1: プロジェクト言語の検出

README.md の先頭を読んで主要言語を判定する:

```bash
cat README.md 2>/dev/null | head -150
```

判定基準:
- README.md が主に**日本語** → Issue 本文を **日本語** で作成
- README.md が主に**英語** または存在しない → Issue 本文を **英語** で作成
- 両言語が混在する場合は英語を優先

> **注意**: ユーザーとの対話（質問・確認）は常に日本語で行う。
> ただし Issue のタイトル・本文はこの判定に従った言語で書く。

## Step 2: 利用可能なラベルの確認

```bash
gh label list
```

## Step 3: 情報収集

ユーザーに以下を質問する:

1. **Issue の種類**（以下から選択、または自由入力）
   - `bug` — 期待通りに動かない
   - `enhancement` — 既存機能の改善
   - `feature` — 新機能の提案
   - `question` — 質問・相談
   - `documentation` — ドキュメントの追加・修正
   - `chore` — メンテナンス・雑務

2. **タイトル** — 一行で伝わる短い件名（`$ARGUMENTS` がある場合はそれを元に提案してよい）

3. **詳細**
   - バグ: 何が起こるか / 何が期待されるか / 再現手順
   - Feature/Enhancement: 何をしたいか・なぜ必要か・どう実現するか
   - Question: 聞きたいこと

4. **追加情報**（任意）
   - 関連 Issue/PR 番号
   - 環境情報（OS, バージョンなど）
   - スクリーンショットや補足

## Step 4: Issue 本文の生成

収集した情報と検出した言語をもとに Issue 本文を生成する。

### バグ報告テンプレート（英語の場合）

```
## Description

<what is wrong>

## Steps to Reproduce

1.
2.
3.

## Expected Behavior

<what should happen>

## Actual Behavior

<what happens instead>

## Environment

- OS:
- Version:
```

### Feature / Enhancement テンプレート（英語の場合）

```
## Summary

<what and why>

## Proposed Solution

<how>

## Alternatives Considered

<other approaches, if any>
```

日本語プロジェクトの場合はテンプレートの見出しも日本語にする。

## Step 5: プレビューと確認

作成予定の Issue の内容をユーザーに提示する:

```
---
タイトル : <title>
ラベル   : <labels or "なし">

<body>
---
```

「このIssueを作成しますか？ (yes / edit / cancel)」と尋ねる。

- **yes** → Step 6 へ進む
- **edit** → 修正点を聞いて本文を更新し、再度プレビューを表示する
- **cancel** → 中断する

## Step 6: Issue の作成

```bash
gh issue create \
  --title "<title>" \
  --label "<label>" \
  --body "$(cat <<'EOF'
<body>
EOF
)"
```

作成後、Issue の URL を表示してユーザーに伝える。

ラベルが存在しない場合は `--label` を省略する。
