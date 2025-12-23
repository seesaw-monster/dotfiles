#!/bin/bash
# stdinからJSON入力を読み取る
input=$(cat)
DATETIME=`date ':%Y/%m%d %H:%M'`

MODEL_DISPLAY=$(echo "$input" | jq -r '.model.display_name')
CURRENT_DIR=$(echo "$input" | jq -r '.workspace.current_dir')

# コンテキスト使用率を計算
CONTEXT_SIZE=$(echo "$input" | jq -r '.context_window.context_window_size')
USAGE=$(echo "$input" | jq '.context_window.current_usage')

if [ "$USAGE" != "null" ] && [ "$CONTEXT_SIZE" != "null" ] && [ "$CONTEXT_SIZE" -gt 0 ] 2>/dev/null; then
    # Autocompact buffer（約45Kトークン）を考慮した実質使用量を計算
    AUTOCOMPACT_BUFFER=45000
    CURRENT_TOKENS=$(echo "$USAGE" | jq '.input_tokens + .cache_creation_input_tokens + .cache_read_input_tokens')
    CURRENT_TOKENS=$((CURRENT_TOKENS + AUTOCOMPACT_BUFFER))
    PERCENT_USED=$((CURRENT_TOKENS * 100 / CONTEXT_SIZE))
    CONTEXT_INFO="${PERCENT_USED}%"
else
    # 使用量が取得できない場合でも Autocompact buffer 分は表示
    CONTEXT_INFO="22%"
fi

CCUSAGE=$(echo "$input" | npx ccusage@latest statusline)
# ccusageの出力から料金とブロック情報を含む全体を抽出
BLOCK_TIME=$(echo "$CCUSAGE" | grep -o '\$[0-9]\+\.[0-9]\+ block ([0-9]\+[hm] [0-9]\+[hm] left)' | head -1)
# フォールバック: 料金情報がない場合は残り時間のみを抽出
if [ -z "$BLOCK_TIME" ]; then
    BLOCK_TIME=$(echo "$CCUSAGE" | grep -o '[0-9]\+[hm] [0-9]\+[hm] left' | head -1)
fi

# gitリポジトリ内の場合はgitブランチと状態を表示
GIT_BRANCH=""
if git rev-parse --git-dir > /dev/null 2>&1; then
    BRANCH=$(git branch --show-current 2>/dev/null)
    if [ -n "$BRANCH" ]; then
        # 各種git情報を効率的に取得
        AHEAD=""
        BEHIND=""
        STAGED=""
        UNSTAGED=""
        UNTRACKED=""
        
        # リモートブランチが存在する場合のみ差分をチェック
        if git rev-parse --verify @{upstream} > /dev/null 2>&1; then
            # 先行・遅れ数を一度に取得（2つのrevlistを並列実行）
            COUNTS=$(git rev-list --count --left-right @{upstream}...HEAD 2>/dev/null)
            if [ -n "$COUNTS" ]; then
                BEHIND_COUNT=$(echo "$COUNTS" | cut -f1)
                AHEAD_COUNT=$(echo "$COUNTS" | cut -f2)
                
                # 先行している場合
                [ "$AHEAD_COUNT" -gt 0 ] && AHEAD="⇡${AHEAD_COUNT}"
                
                # 遅れている場合
                [ "$BEHIND_COUNT" -gt 0 ] && BEHIND="⇣${BEHIND_COUNT}"
            fi
        fi
        
        # git status情報を一括取得（porcelain形式で効率化）
        GIT_STATUS=$(git status --porcelain 2>/dev/null)
        if [ -n "$GIT_STATUS" ]; then
            # ステージされたファイル数（最初の文字がスペース以外）
            STAGED_COUNT=$(echo "$GIT_STATUS" | grep -c '^[MADRC]' 2>/dev/null || echo 0)
            [ "$STAGED_COUNT" -gt 0 ] && STAGED="+${STAGED_COUNT}"
            
            # 変更されたファイル数（2番目の文字がスペース以外）
            UNSTAGED_COUNT=$(echo "$GIT_STATUS" | grep -c '^.[MD]' 2>/dev/null || echo 0)
            [ "$UNSTAGED_COUNT" -gt 0 ] && UNSTAGED="!${UNSTAGED_COUNT}"
            
            # 未追跡ファイル数（??で始まる行）
            UNTRACKED_COUNT=$(echo "$GIT_STATUS" | grep -c '^??' 2>/dev/null || echo 0)
            [ "$UNTRACKED_COUNT" -gt 0 ] && UNTRACKED="?${UNTRACKED_COUNT}"
        fi
        
        # 表示文字列を組み立て（p10k.zshと同じ色設定）
        STATUS_INFO=""
        if [ -n "$BEHIND" ] || [ -n "$AHEAD" ] || [ -n "$STAGED" ] || [ -n "$UNSTAGED" ] || [ -n "$UNTRACKED" ]; then
            # リモート差分情報（緑色 - cleanと同じ）
            REMOTE_INFO=""
            [ -n "$BEHIND" ] && REMOTE_INFO="${REMOTE_INFO} \033[38;5;76m${BEHIND}\033[0m"
            [ -n "$AHEAD" ] && REMOTE_INFO="${REMOTE_INFO}\033[38;5;76m${AHEAD}\033[0m"
            
            # git status情報（色分け）
            GIT_STATUS_INFO=""
            [ -n "$STAGED" ] && GIT_STATUS_INFO="${GIT_STATUS_INFO} \033[38;5;178m${STAGED}\033[0m"
            [ -n "$UNSTAGED" ] && GIT_STATUS_INFO="${GIT_STATUS_INFO} \033[38;5;178m${UNSTAGED}\033[0m"
            [ -n "$UNTRACKED" ] && GIT_STATUS_INFO="${GIT_STATUS_INFO} \033[38;5;39m${UNTRACKED}\033[0m"
            
            STATUS_INFO="${REMOTE_INFO}${GIT_STATUS_INFO}"
        fi
        
        GIT_BRANCH=" \033[38;5;76m$BRANCH\033[0m$STATUS_INFO"
    fi
fi

echo -e "[$MODEL_DISPLAY | $CONTEXT_INFO] \033[38;5;39m${CURRENT_DIR##*/}\033[0m$GIT_BRANCH | $BLOCK_TIME | $DATETIME"
