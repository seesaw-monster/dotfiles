return {
  'mattn/vim-maketable',
  config = function()
    -- Visual mode keymaps
    vim.keymap.set('v', '<leader>mt', ':MakeTable<CR>', { noremap = true, silent = true, desc = 'Convert to Markdown table' })
    vim.keymap.set('v', '<leader>mt!', ':MakeTable!<CR>', { noremap = true, silent = true, desc = 'Convert to Markdown table (force, 1st line as header)' })

    -- Normal mode keymap
    vim.keymap.set('n', '<leader>um', ':UnmakeTable<CR>', { noremap = true, silent = true, desc = 'Convert Markdown table to CSV' })
  end,
}
