return {
  'neovim/nvim-lspconfig',
  config = function()
    -- Diagnostic display settings
    -- 診断表示の設定: アイコンのみ表示、行末テキストは非表示
    vim.diagnostic.config({
      virtual_text = false,      -- 行末の診断テキストを非表示
      signs = true,              -- サイン列にアイコン表示
      underline = true,          -- エラー箇所に下線
      update_in_insert = false,  -- 挿入モード中は更新しない
      severity_sort = true,      -- 重要度でソート
      float = {
        border = "rounded",      -- フロートウィンドウの境界線
        source = true,           -- 診断ソースを表示
      },
    })

    -- Diagnostic signs (icons)
    -- 診断アイコンの設定
    local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
    for type, icon in pairs(signs) do
      local hl = "DiagnosticSign" .. type
      vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
    end

    -- Key mappings
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ctx)
        local set = vim.keymap.set
        local opts = { buffer = true }

        -- LSP buffer operations
        set("n", "gD", vim.lsp.buf.declaration, opts)
        set("n", "gd", vim.lsp.buf.definition, opts)
        set("n", "K", vim.lsp.buf.hover, opts)
        set("n", "gi", vim.lsp.buf.implementation, opts)
        set("n", "<C-k>", vim.lsp.buf.signature_help, opts)
        set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, opts)
        set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, opts)
        set("n", "<space>wl", function()
          print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
        end, opts)
        set("n", "<space>D", vim.lsp.buf.type_definition, opts)
        set("n", "<space>rn", vim.lsp.buf.rename, opts)
        set("n", "<space>ca", vim.lsp.buf.code_action, opts)
        set("n", "gr", vim.lsp.buf.references, opts)
        set("n", "<space>e", vim.diagnostic.open_float, opts)
        set("n", "[d", vim.diagnostic.goto_prev, opts)
        set("n", "]d", vim.diagnostic.goto_next, opts)
        set("n", "<space>q", vim.diagnostic.setloclist, opts)

        -- Formatting (updated from deprecated API)
        -- フォーマット（非推奨APIから更新）
        set("n", "<space>f", function()
          vim.lsp.buf.format({ async = true })
        end, opts)
      end,
    })
  end,
}
