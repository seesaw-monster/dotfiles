return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    indent = {
      enabled = true,
      indent = {
        enabled = true,
        char = '│',
      },
      scope = {
        enabled = true,
        char = '│',
      },
      animate = {
        enabled = false,
      },
      chunk = {
        enabled = false,
      },
    },
  },
  config = function(_, opts)
    require('snacks').setup(opts)
  end,
  init = function()
    vim.api.nvim_create_autocmd('User', {
      pattern = 'VeryLazy',
      callback = function()
        Snacks.indent.enable()
      end,
    })
  end,
}
