-- Neovim Configuration Entry Point
-- 基本設定の読み込み
require("config.base")
require("config.autocmd")
require("config.keymaps")

-- lazy.nvim のセットアップ
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- プラグイン設定の自動読み込み
require("lazy").setup({
  { import = "plugins.colorscheme" },
  { import = "plugins.ui" },
  { import = "plugins.editor" },
  { import = "plugins.filer" },
  { import = "plugins.lsp" },
  { import = "plugins.debug" },
  { import = "plugins.preview" },
  { import = "plugins.utils" },
  { import = "plugins.ai" },
}, {
  defaults = { lazy = false },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
