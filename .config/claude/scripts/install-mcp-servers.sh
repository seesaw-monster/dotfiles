#!/bin/bash

# MCP Servers Installation Script
# このスクリプトはClaude Code用のMCPサーバーを一括インストールします

set -e  # エラーが発生した場合にスクリプトを停止

# 色付きの出力用の関数
print_info() {
    echo -e "\033[1;34m[INFO]\033[0m $1"
}

print_success() {
    echo -e "\033[1;32m[SUCCESS]\033[0m $1"
}

print_error() {
    echo -e "\033[1;31m[ERROR]\033[0m $1"
}

print_warning() {
    echo -e "\033[1;33m[WARNING]\033[0m $1"
}

# MCPサーバーをインストールする関数
install_mcp_server() {
    local server_name=$1
    local install_command=$2
    
    print_info "Installing $server_name MCP server..."
    
    if eval "$install_command"; then
        print_success "$server_name MCP server installed successfully!"
    else
        print_error "Failed to install $server_name MCP server"
        return 1
    fi
}

# メイン処理
main() {
    print_info "Starting MCP servers installation..."
    
    # Claude Code がインストールされているかチェック
    if ! command -v claude &> /dev/null; then
        print_error "Claude Code is not installed. Please install it first:"
        echo "npm install -g @anthropic-ai/claude-code"
        exit 1
    fi
    
    # コアMCPサーバーのインストール（GitHub MCPはオプション）
    # セキュリティ: サプライチェーン攻撃対策のため、バージョンを固定しています
    # 新しいバージョンが利用可能になった場合は、以下のコマンドで確認してから更新してください：
    # npm view @upstash/context7-mcp version
    install_mcp_server "Serena" "claude mcp add serena -s user -- uvx --from git+https://github.com/oraios/serena serena-mcp-server --context ide-assistant --project \$(pwd)"
    install_mcp_server "Context7" "claude mcp add context7 -s user -- npx -y @upstash/context7-mcp@1.0.16"

    print_success "Core MCP servers installed successfully!"

    # インストールされたサーバーの一覧を表示
    print_info "Listing installed MCP servers:"
    claude mcp list

    # Serenaの設定についての注意事項
    print_warning "注意: Serenaを使用する際にWebブラウザが自動起動する場合は、"
    print_warning "~/.serena/serena_config.yml の web_dashboard_open_on_launch を false に設定してください。"

    # GitHub MCPについてのオプション情報
    print_info ""
    print_info "GitHub MCP サーバーはオプションです（コンテキスト使用量を削減するため、デフォルトではインストールされません）"
    print_info "通常の GitHub 操作には gh CLI を使用してください："
    print_info "  - /issue-handling <番号>  - gh issue view を使用"
    print_info "  - /make-pr <ブランチ>     - gh pr create を使用"
    print_info "  - /review-handling <番号> - gh pr view, gh api を使用"
    print_info ""
    print_info "GitHub MCP が必要な場合は、以下のコマンドでインストールできます："
    print_info "  mise run install-github"
}

# スクリプトが直接実行された場合のみメイン処理を実行
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
