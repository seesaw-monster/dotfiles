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
    
    # 各MCPサーバーのインストール
    # セキュリティ: サプライチェーン攻撃対策のため、バージョンを固定しています
    # 新しいバージョンが利用可能になった場合は、以下のコマンドで確認してから更新してください：
    # npm view @playwright/mcp version
    # npm view @upstash/context7-mcp version
    install_mcp_server "Playwright" "claude mcp add playwright -s user -- npx @playwright/mcp@0.0.35"
    install_mcp_server "Serena" "claude mcp add serena -s user -- uvx --from git+https://github.com/oraios/serena serena-mcp-server --context ide-assistant --project \$(pwd)"
    install_mcp_server "Context7" "claude mcp add context7 -s user -- npx -y @upstash/context7-mcp@1.0.16"
    install_mcp_server "GitHub" "claude mcp add --transport http github -s user https://api.githubcopilot.com/mcp -H \"Authorization: Bearer \$GITHUB_PERSONAL_ACCESS_TOKEN\""
    
    print_success "All MCP servers installed successfully!"
    
    # インストールされたサーバーの一覧を表示
    print_info "Listing installed MCP servers:"
    claude mcp list
    
    # Serenaの設定についての注意事項
    print_warning "注意: Serenaを使用する際にWebブラウザが自動起動する場合は、"
    print_warning "~/.serena/serena_config.yml の web_dashboard_open_on_launch を false に設定してください。"

    # GitHub MCP serverのトークン設定についての注意事項
    print_warning ""
    print_warning "注意: GitHub MCP serverを使用するには、GitHub Personal Access Token (PAT) の設定が必要です。"
    print_warning "詳細な設定手順は ~/.claude/CLAUDE.md を参照してください。"
    print_warning ""
    print_warning "簡易手順："
    print_warning "1. GitHub Settings > Developer settings > Personal access tokens > Tokens (classic) でトークンを作成"
    print_warning "2. 環境変数を設定: export GITHUB_PERSONAL_ACCESS_TOKEN=your_token_here"
    print_warning "3. .zshrc に追加して永続化することを推奨"
}

# スクリプトが直接実行された場合のみメイン処理を実行
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi
