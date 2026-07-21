---
description: ステージング前(未ステージ)の差分を .coderabbit.yaml の設定に基づいてローカルレビューする
allowed-tools: Bash, Read, Glob, Write
argument-hint: (引数なし) git add 前の変更をレビュー
---

# /review-diff-code — ステージング前ローカルレビュー

未ステージの変更（`git diff`）を `.coderabbit.yaml` の設定に基づいてレビューし、ローカルに表示・`.md` ファイルへ出力する。PR 投稿は行わない。

<instructions>

## Step 1: 未ステージ差分の取得・存在チェック

以下を実行して未ステージ差分を取得する:

```bash
git diff --name-only
git diff
```

ファイル一覧が空の場合は「未ステージの変更がありません。`git add` 前の差分が対象です（ステージ済み変更は `/review-diff-code` の対象外です）」と伝えて**終了**。

以下を変数として保持する:
- `changedFiles`: `git diff --name-only` の出力（行区切りのファイルパス一覧）
- `fullDiff`: `git diff` の出力（差分本文）

## Step 2: `.coderabbit.yaml` の読み込み（任意）

プロジェクトルートの `.coderabbit.yaml` を Read で読み込む。存在しなければ `.coderabbit.yml` を試みる。

どちらも存在しない場合:
- 「`.coderabbit.yaml` が見つからないため、汎用観点（profile: chill 相当）でレビューします」と一言告知
- 以下のデフォルト値を使用して Step 4 へ進む:
  - `profile`: `"chill"`
  - `toneInstructions`: `""`
  - `pathInstructions`: `[]`
  - `pathFilters`: `[]`
  - `knowledgeEnabled`: `false`

存在する場合は以下を抽出する:
- `profile`: `reviews.profile`（`"chill"` または `"assertive"`、未設定なら `"chill"`）
- `toneInstructions`: `tone_instructions`（未設定なら空文字列）
- `pathInstructions`: `reviews.path_instructions`（配列 `{path, instructions}`、未設定なら `[]`）
- `pathFilters`: `reviews.path_filters`（`!` prefix の除外パターン配列、未設定なら `[]`）
- `knowledgeEnabled`: `knowledge_base.code_guidelines.enabled`（未設定なら `false`）
- `knowledgePatterns`: `knowledge_base.code_guidelines.filePatterns`（`knowledgeEnabled` が true のとき）

## Step 3: knowledge_base の解決

`knowledgeEnabled` が `false` の場合は `knowledgeContext` を空文字列にして Step 4 へ。

`true` の場合は `knowledgePatterns` の glob を Glob ツールで解決し、マッチしたファイルを Read する。

**ガードレール:**
- 1 ファイル 500 行超は先頭 500 行のみ読み込む（切り詰めたファイル名をログに出す）
- 合計 5,000 行超で打ち切り（打ち切った旨をログに出す）
- `.kiro/specs/**` や `docs/specs/**` にマッチするファイルは、`changedFiles` のパスや変更ファイルの feature 番号（例: `023`）を含む spec ディレクトリのファイルだけ含める。番号が特定できなければ spec は全てスキップ
- 拡張子が `.png`, `.jpg`, `.jpeg`, `.gif`, `.webp`, `.svg`, `.ico`, `.woff`, `.woff2`, `.ttf`, `.eot`, `.bin`, `.gen.go`, `.gen.yaml` などのバイナリ・生成物はスキップ

各ファイルを `--- <ファイルパス> ---` ヘッダー付きで連結し `knowledgeContext` とする。

## Step 4: `path_filters` でファイル除外

`changedFiles` の各ファイルに `pathFilters` を**順番に**適用する。

除外ルール:
- `!` prefix のパターンにマッチするファイルを除外
- `**` は任意のディレクトリ深さにマッチ
- `*` は単一階層のワイルドカード

`pathFilters` が空の場合は全ファイルをそのまま残す。

この時点で残ったファイルを `filteredFiles` とする。

## Step 5: `path_instructions` でグループ化

`pathInstructions` の各エントリの `path` パターンに対して `filteredFiles` をマッチングする。

**重要**: 1 つのファイルが複数のパターンにマッチする場合は **両方のグループに含める**（CodeRabbit の仕様と同じ）。

マッチするファイルが 0 件のグループはスキップする。

`pathInstructions` が空の場合、または全てのグループがスキップされた場合:
- `filteredFiles` 全体を 1 グループ（key: `"default"`、instructions: `""`）として扱う

各グループ:
- `key`: パスパターンから短い kebab-case で生成（例: `backend/**/*.go` → `backend-go`）
- `instructions`: そのパターンの instructions 全文
- `files`: マッチしたファイルパスの配列

## Step 6: グループごとにレビュー実行

各グループについて以下の手順でレビューする（順番に実行、並列起動はしない）:

### 差分の取得

```bash
git diff -- <ファイル1> <ファイル2> ...
```

差分が空のグループはスキップ。

### レビュープロンプトの構築

以下の情報をコンテキストとして使用する:

1. **profile**: `assertive` なら厳格・網羅的に、`chill` なら建設的・丁寧に
2. **toneInstructions**: 指定があれば口調・スタイルに反映
3. **グループの instructions**: そのパスパターンに固有のレビュー観点（存在する場合）
4. **knowledgeContext**: プロジェクト規約（存在する場合）
5. **差分本文**: 実際の変更内容

### レビュー観点（`instructions` が空の場合の汎用観点）

- バグ・ロジックエラー・境界値の漏れ
- セキュリティ問題（インジェクション、認証/認可の漏れ、機密情報の露出など）
- パフォーマンス上の問題（不必要なループ、N+1 クエリなど）
- コードの可読性・保守性（命名、重複、過度な複雑さ）
- エラーハンドリングの漏れ
- テスト観点（境界値、エラー系のカバレッジ）

### 指摘の分類

各指摘を severity 別に分類する:
- `critical`: バグ・セキュリティ問題など必ず修正すべきもの
- `warning`: 潜在的な問題・見逃しやすいリスク
- `suggestion`: より良い実装・リファクタリング提案
- `nitpick`: スタイル・微細な改善点

## Step 7: 結果生成

全グループのレビュー結果をまとめて**日本語**の Markdown として生成する。

### フォーマット

```
## /review-diff-code 結果

### [グループ名] path: <パターン> (<ファイル数>ファイル)

#### critical (N件)
- **[<ファイル>:<行>] <タイトル>**
  <説明>（必要なら修正案）

#### warning (N件)
...

#### suggestion (N件)
...

#### nitpick (N件)
...

---
### [次のグループ]
...

---
**合計**: critical: N / warning: N / suggestion: N / nitpick: N
```

指摘が 0 件のグループは「指摘なし ✓」と表示。
全体で指摘が 0 件なら「**指摘なし ✓** — ステージングして問題ありません」のみを本文とする。

この Markdown 本文を `reviewMarkdown` として保持する。

## Step 8: ファイル出力・表示

1. `git rev-parse --show-toplevel` でリポジトリのルートパスを取得する
2. ルート直下の `review-diff-code.md` に `reviewMarkdown` を Write ツールで書き込む（既存ファイルがあれば上書き）
3. 同じ内容をそのままチャット上にも表示する
4. 末尾に一言添える: 「レビュー結果を `review-diff-code.md` に出力しました（毎回上書きされます。リポジトリにコミットしたくない場合は `.gitignore` への追加を検討してください）」

**PR への投稿は行わない。**

## エラーハンドリング

- 未ステージ差分なし → Step 1 で案内して終了
- `.coderabbit.yaml` なし → 告知してフォールバック（停止しない）
- git リポジトリ外 → `git diff` のエラーを表示して終了

</instructions>
