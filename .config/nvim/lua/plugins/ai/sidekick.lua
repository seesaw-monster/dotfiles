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
      win = {
        layout = "right", -- 右側にサイドパネル表示
        split = {
          width = 80, -- サイドパネル幅
        },
      },
    },
  },
  -- stylua: ignore
  keys = {
    -- Claude Code 直接起動
    {
      "<leader>ac",
      function()
        require("sidekick.cli").toggle({ name = "claude", focus = true })
      end,
      desc = "Sidekick Claude Toggle",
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
