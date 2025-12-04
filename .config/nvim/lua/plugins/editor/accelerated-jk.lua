return {
  'rainbowhxch/accelerated-jk.nvim',
  config = function()
    -- smooth moving
    vim.api.nvim_set_keymap('n', 'gj', 'gj', { noremap = false, silent = true })
    vim.api.nvim_set_keymap('n', 'gk', 'gk', { noremap = false, silent = true })
    vim.api.nvim_set_keymap('n', 'gl', 'l', { noremap = false, silent = true })
    vim.api.nvim_set_keymap('n', 'gh', 'h', { noremap = false, silent = true })

    -- accelerated-jk
    vim.api.nvim_set_keymap('n', 'j', '<Plug>(accelerated_jk_gj)', {})
    vim.api.nvim_set_keymap('n', 'k', '<Plug>(accelerated_jk_gk)', {})
  end,
}
