return {
  'y3owk1n/undo-glow.nvim',
  version = '*',
  event = 'VeryLazy',
  opts = {
    animation = {
      enabled = true,
      duration = 300,
      animation_type = 'fade',
    },
  },
  keys = {
    { 'u',   function() require('undo-glow').undo() end,          desc = 'Undo with glow' },
    { 'U',   function() require('undo-glow').redo() end,          desc = 'Redo with glow' },
    { 'p',   function() require('undo-glow').paste_below() end,   desc = 'Paste below with glow' },
    { 'P',   function() require('undo-glow').paste_above() end,   desc = 'Paste above with glow' },
    { 'n',   function() require('undo-glow').search_next() end,   desc = 'Search next with glow' },
    { 'N',   function() require('undo-glow').search_prev() end,   desc = 'Search prev with glow' },
    { '*',   function() require('undo-glow').search_star() end,   desc = 'Search star with glow' },
    { '#',   function() require('undo-glow').search_hash() end,   desc = 'Search hash with glow' },
    {
      'gc',
      function()
        local pos = vim.fn.getpos('.')
        vim.schedule(function() vim.fn.setpos('.', pos) end)
        return require('undo-glow').comment()
      end,
      mode = { 'n', 'x' },
      desc = 'Toggle comment with highlight',
      expr = true,
      noremap = true,
    },
    {
      'gc',
      function() require('undo-glow').comment_textobject() end,
      mode = 'o',
      desc = 'Comment textobject with highlight',
      noremap = true,
    },
    {
      'gcc',
      function() return require('undo-glow').comment_line() end,
      mode = 'n',
      desc = 'Toggle comment line with highlight',
      expr = true,
      noremap = true,
    },
  },
  init = function()
    -- Yank highlight
    vim.api.nvim_create_autocmd('TextYankPost', {
      callback = function() require('undo-glow').yank() end,
    })
    -- Cursor moved beacon (beacon.nvim-like behavior)
    vim.api.nvim_create_autocmd('CursorMoved', {
      callback = function() require('undo-glow').cursor_moved() end,
    })
  end,
}
