-- <C-n> でファイルツリーを表示・非表示する（右側）
vim.api.nvim_set_keymap('n', '<C-n>', ':Fern . -reveal=% -drawer -right -toggle -width=30<CR>', {noremap=true, silent=true})
