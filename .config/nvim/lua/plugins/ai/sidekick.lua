-- sidekick.nvim: Neovim AI sidekick with Claude Code CLI integration
-- AI CLI ツール（Claude Code など）を Neovim 内から直接呼び出す
return {
  "folke/sidekick.nvim",
  event = "VeryLazy",
  opts = {
    nes = {
      enabled = false, -- Copilot NES は無効（CLI 統合のみ使用）
    },
    cli = {
      watch = true, -- AI CLI によるファイル変更を自動検知
      tools = {
        claude = {
          -- グローバル設定 (~/.claude/settings.json) の "tui": "fullscreen" を
          -- Neovim ターミナル内でだけ上書きする。fullscreen (altスクリーン) は
          -- :terminal バッファのスクロールバックを無効化してしまうため。
          -- --settings は設定優先順位で User 設定より上位なので確実に上書きできる。
          cmd = { "claude", "--settings", '{"tui":"default"}' },
        },
      },
      win = {
        layout = "right", -- 右側にサイドパネル表示
        split = {
          width = 80, -- サイドパネル幅
        },
        keys = {
          nav_left = false, -- disable <C-h> nav so it passes through as backspace
        },
      },
    },
  },
  -- stylua: ignore
  keys = {
    {
      "<leader>ac",
      function()
        local cli = require("sidekick.cli")
        local filetype = vim.bo.filetype
        local filepath = vim.fn.expand("%:.")

        -- sidekick を開く（外部セッション除外、直接ターゲット選択）
        local State = require("sidekick.cli.state")
        local all = State.get({ name = "claude" })

        -- Prefer existing sidekick terminal, otherwise start new session
        local target
        for _, s in ipairs(all) do
          if s.terminal then
            target = s
            break
          end
        end
        if not target then
          for _, s in ipairs(all) do
            if not s.session then
              target = s
              break
            end
          end
        end

        if target then
          local state, attached = State.attach(target)
          vim.schedule(function()
            if state and state.terminal then
              if not attached then
                state.terminal:toggle()
              end
              if state.terminal:is_open() then
                state.terminal:focus()
              end
            end
          end)
        end

        -- gitcommit ファイルタイプの場合: /akapen <commit内容> を事前入力
        if filetype == "gitcommit" then
          local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
          local commit_lines = {}
          for _, line in ipairs(lines) do
            if line:match("^#") then break end
            if line ~= "" then
              table.insert(commit_lines, line)
            end
          end
          local commit_msg = table.concat(commit_lines, " ")

          if commit_msg ~= "" then
            vim.defer_fn(function()
              cli.send({ msg = "/akapen " .. commit_msg, submit = false })
            end, 100)
          end

        -- 通常のファイルの場合: @filepath を事前入力
        elseif filepath ~= "" then
          vim.defer_fn(function()
            cli.send({ msg = "@" .. filepath, submit = false })
          end, 100)
        end
      end,
      desc = "Sidekick Claude Toggle (with context)",
      mode = { "n", "v" },
    },
    -- CLI ツール選択
    {
      "<leader>as",
      function()
        require("sidekick.cli").select({ filter = { installed = true } })
      end,
      desc = "Sidekick Select CLI",
      mode = { "n" },
    },
    -- ビジュアル選択を CLI に送信
    {
      "<leader>as",
      function()
        require("sidekick.cli").send({ selection = true })
      end,
      mode = { "v" },
      desc = "Sidekick Send Visual Selection",
    },
    -- プロンプト選択
    {
      "<leader>ap",
      function()
        require("sidekick.cli").prompt()
      end,
      mode = { "n", "v" },
      desc = "Sidekick Select Prompt",
    },
    -- フォーカス切り替え
    {
      "<C-.>",
      function()
        require("sidekick.cli").focus()
      end,
      mode = { "n", "x", "i", "t" },
      desc = "Sidekick Switch Focus",
    },
  },
}
