return {
  'potamides/pantran.nvim',
  keys = {
    { '<leader>tw', '<cmd>Pantran<CR>', mode = { 'n', 'x' }, noremap = true, silent = true, desc = 'Open translation window (pantran)' },
  },
  config = function()
    require("pantran").setup({
      default_engine = "google",
      engines = {
        google = {
          default_source = "ja",
          default_target = "en",
        },
      },
      ui = {
        width_percentage = 0.8,
        height_percentage = 0.8,
      },
    })
  end,
}
