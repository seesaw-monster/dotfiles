#!/bin/bash

# ==============================================
# macOS defaults 設定スクリプト
# defaults コマンドを使用して macOS のシステム設定を管理
# ==============================================

set -e

# 色付き出力（setup_mac と同じパターン）
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
echo_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
echo_step() { echo -e "${BLUE}[STEP]${NC} $1"; }

# 汎用関数: defaults 設定を適用
apply_default() {
    local domain=$1 key=$2 type=$3 value=$4 description=$5
    echo_info "$description"

    local current_value
    current_value=$(defaults read "$domain" "$key" 2>/dev/null || echo "")

    # bool 型の場合、1/0 と true/false を正規化して比較
    local expected_value="$value"
    if [ "$type" = "bool" ]; then
        if [ "$value" = "true" ]; then
            expected_value="1"
        elif [ "$value" = "false" ]; then
            expected_value="0"
        fi
    fi

    if [ "$current_value" = "$expected_value" ]; then
        echo_info "  -> 既に設定済み"
        return 0
    fi

    defaults write "$domain" "$key" "-$type" "$value"
    echo_info "  -> 設定完了"
}

# ==============================================
# メイン処理
# ==============================================

echo_info "macOS defaults 設定を適用します"
echo ""

# Finder 設定
echo_step "Finder 設定"
apply_default "com.apple.finder" "AppleShowAllFiles" "bool" "true" \
    "隠しファイルを表示"

echo ""

# Window Manager 設定
echo_step "Window Manager 設定"
apply_default "com.apple.WindowManager" "EnableTilingByEdgeDrag" "bool" "false" \
    "画面端へのドラッグによるタイル提案を無効化(yabai との競合を回避)"
apply_default "com.apple.WindowManager" "EnableTopTilingByEdgeDrag" "bool" "false" \
    "メニューバーへのドラッグによるフルスクリーン化を無効化"

echo ""

# 設定を反映するために Finder / Dock を再起動
echo_step "設定の反映"
echo_info "Finder を再起動しています..."
killall Finder 2>/dev/null || true
echo_info "Dock を再起動しています..."
launchctl kickstart -k "gui/$(id -u)/com.apple.Dock.agent" 2>/dev/null || true

echo ""
echo_info "macOS defaults 設定が完了しました！"
