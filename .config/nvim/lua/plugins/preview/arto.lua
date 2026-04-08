-- arto.vim: Open Markdown files in Arto.app (native macOS Markdown reader)
-- https://github.com/arto-app/arto.vim
return {
  "arto-app/arto.vim",
  cmd = { "Arto", "ArtoVersion" },
  keys = {
    { "<leader>ao", "<cmd>Arto<CR>", desc = "Open in Arto" },
  },
}
