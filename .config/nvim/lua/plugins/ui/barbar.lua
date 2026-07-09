return {
  'romgrk/barbar.nvim',
  dependencies = {
    'lewis6991/gitsigns.nvim',
    'nvim-tree/nvim-web-devicons',
  },
  -- 自前でキーマップを定義するため、barbar側の自動キーマップ設定は無効化する
  init = function() vim.g.barbar_auto_setup = false end,
  version = '^1.0.0',
  config = function()
    require('barbar').setup({
      animation = true,
    })

    local map = vim.keymap.set
    local opts = { silent = true }

    -- バッファ切り替え（Altキーは macOS ターミナルで化けやすいため Tab/S-Tab を使用）
    map('n', '<Tab>', '<Cmd>BufferNext<CR>', vim.tbl_extend('force', opts, { desc = 'Next buffer' }))
    map('n', '<S-Tab>', '<Cmd>BufferPrevious<CR>', vim.tbl_extend('force', opts, { desc = 'Previous buffer' }))

    -- バッファ操作（<leader>b は DapToggleBreakpoint と衝突するため <leader>t を使用）
    map('n', '<leader>tp', '<Cmd>BufferPin<CR>', vim.tbl_extend('force', opts, { desc = 'Pin buffer' }))
    map('n', '<leader>tx', '<Cmd>BufferClose<CR>', vim.tbl_extend('force', opts, { desc = 'Close buffer' }))
    map('n', '<leader>tp', '<Cmd>BufferPick<CR>', vim.tbl_extend('force', opts, { desc = 'Pick buffer' }))
    map('n', '<leader>t<', '<Cmd>BufferMovePrevious<CR>', vim.tbl_extend('force', opts, { desc = 'Move buffer left' }))
    map('n', '<leader>t>', '<Cmd>BufferMoveNext<CR>', vim.tbl_extend('force', opts, { desc = 'Move buffer right' }))

    -- 番号によるバッファジャンプ
    for i = 1, 9 do
      map('n', '<leader>' .. i, '<Cmd>BufferGoto ' .. i .. '<CR>',
        vim.tbl_extend('force', opts, { desc = 'Goto buffer ' .. i }))
    end
  end,
}
