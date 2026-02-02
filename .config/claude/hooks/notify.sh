#!/bin/bash
# Claude Code notification hook
# Reads hook input from stdin and shows macOS notification with project context

INPUT=$(cat)
CWD=$(echo "$INPUT" | jq -r '.cwd // empty')
PROJECT_NAME=$(basename "${CWD:-$PWD}")

EVENT=$(echo "$INPUT" | jq -r '.hook_event_name // empty')

case "$EVENT" in
  Stop)
    MESSAGE="${PROJECT_NAME} の作業が完了しました"
    ;;
  Notification)
    MESSAGE="${PROJECT_NAME} で許可を求めています"
    ;;
  *)
    MESSAGE="${PROJECT_NAME} から通知があります"
    ;;
esac

osascript -e "display notification \"${MESSAGE}\" with title \"Claude Code\" sound name \"Glass\""
