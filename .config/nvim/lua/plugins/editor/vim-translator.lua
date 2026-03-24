return {
  'voldikss/vim-translator',
  keys = {
    { '<leader>t', ':TranslateW<CR>', mode = { 'n', 'v' }, noremap = true, silent = true, desc = 'Translate to Japanese (popup)' },
    { '<leader>te', ':TranslateW --target_lang=en<CR>', mode = { 'n', 'v' }, noremap = true, silent = true, desc = 'Translate to English (popup)' },
    { '<leader>tr', ':TranslateR<CR>', mode = { 'n', 'v' }, noremap = true, silent = true, desc = 'Translate and replace to Japanese' },
    { '<leader>tre', ':TranslateR --target_lang=en<CR>', mode = { 'n', 'v' }, noremap = true, silent = true, desc = 'Translate and replace to English' },
  },
  config = function()
    vim.g.translator_target_lang = "ja"
    vim.g.translator_default_engines = { "google" }
  end,
}
