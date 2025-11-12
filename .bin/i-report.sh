#!/bin/bash

# i-report.sh - 業務用朝の作業報告を自動生成してクリップボードにコピー

set -e

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
TEMPLATE_FILE="$REPO_ROOT/docs/template/i-report.md"

# テンプレートファイルの存在確認
if [ ! -f "$TEMPLATE_FILE" ]; then
    echo "❌ エラー: テンプレートファイルが見つかりません: $TEMPLATE_FILE"
    echo ""
    echo "📝 初回セットアップが必要です:"
    echo "  cp $REPO_ROOT/docs/template/i-report.md.template $TEMPLATE_FILE"
    echo "  vim $TEMPLATE_FILE  # YOUR_NAMEを実際の名前に置き換えてください"
    exit 1
fi

# 今日の日付を取得（YYYY/MM/DD形式）
TODAY=$(date '+%Y/%m/%d')

# テンプレートを読み込み、日付を置換してクリップボードにコピー
sed "s/YYYY\/MM\/DD/$TODAY/" "$TEMPLATE_FILE" | pbcopy

echo "✅ 作業報告を生成してクリップボードにコピーしました"
echo "📅 日付: $TODAY"
echo ""
echo "💡 ペーストして使用してください（Cmd+V）"
