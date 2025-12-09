return {
  'nekowasabi/hellshake-yano.vim',
  dependencies = {
    'vim-denops/denops.vim',
  },
  config = function()
    -- Configure hellshake-yano.vim with proper motion key settings
    vim.g.hellshake_yano = {
      -- Enable Japanese text support
      useJapanese = true,

      -- Define motion count for each key (REQUIRED for functionality)
      -- Number indicates how many times to press before hints appear
      perKeyMotionCount = {
        h = 3,  -- Left
        l = 3,  -- Right
        w = 1,  -- Word forward
      },

      -- Minimum word length for hints
      defaultMinWordLength = 2,
    }

    -- Override j/k mappings to prevent hellshake-yano from processing them

    -- Normal mode: delegate j/k to accelerated-jk.nvim
    vim.keymap.set('n', 'j', '<Plug>(accelerated_jk_gj)', {})
    vim.keymap.set('n', 'k', '<Plug>(accelerated_jk_gk)', {})

    -- Visual mode: reset j/k to default behavior
    vim.keymap.set('x', 'j', 'j', { noremap = true, silent = true })
    vim.keymap.set('x', 'k', 'k', { noremap = true, silent = true })
  end,
}
