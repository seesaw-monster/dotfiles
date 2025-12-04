return {
  'lambdalisue/vim-fern',
  dependencies = {
    'lambdalisue/vim-fern-hijack',
    {
      'TheLeoP/fern-renderer-web-devicons.nvim',
      dependencies = { 'nvim-tree/nvim-web-devicons' }
    },
		'yuki-yano/fern-preview.vim'
  },
  config = function()
    -- renderer設定
    vim.g['fern#renderer'] = 'nvim-web-devicons'

    -- augroup
    vim.api.nvim_create_augroup('FernMyConf', { clear = true })

    -- <C-n> でファイルツリーを表示・非表示する（右側）
    vim.api.nvim_set_keymap('n', '<C-n>', ':Fern . -reveal=% -drawer -right -toggle -width=30<CR>', {noremap=true, silent=true})

    -- Display hidden files
    vim.g['fern#default_hidden'] = true

    -- Hide cursor
    vim.g['fern#hide_cursor'] = true

    -- Hide foldcolumn, signcolumn
    vim.api.nvim_create_autocmd('FileType', {
      group = 'FernMyConf',
      pattern = 'fern',
      callback = function()
        vim.opt_local.relativenumber = false
        vim.opt_local.number = false
        vim.opt_local.signcolumn = 'no'
        vim.opt_local.foldcolumn = "0"
				vim.keymap.set('n', 'p', '<Plug>(fern-action-preview:auto:toggle)', { buffer = true })
      end
    })
  end,
}
