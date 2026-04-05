return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    require('lualine').setup({
      options = {
        icons_enabled = true,
        theme = 'auto',
        globalstatus = true, -- 全ウィンドウで共通のステータスラインを使用
      },
      -- 下部ステータスラインにフル情報を表示
      sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', 'diagnostics' },
        lualine_c = { 'filename' },
        lualine_x = {},
        lualine_y = {},
        lualine_z = {
          {
            'searchcount',
            maxcount = 999,
            timeout = 500,
          },
        },
      },
      -- winbar は無効
      winbar = {},
      inactive_winbar = {},
    })
  end,
}
