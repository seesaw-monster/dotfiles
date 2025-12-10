return {
  'kevinhwang91/nvim-ufo',
  dependencies = {
    'kevinhwang91/promise-async',
  },
  event = 'BufReadPost',
  config = function()
    -- Vim基本設定
    vim.o.foldcolumn = '1'
    vim.o.foldlevel = 99
    vim.o.foldlevelstart = 99
    vim.o.foldenable = true

    -- UFO設定
    require('ufo').setup({
      provider_selector = function(bufnr, filetype, buftype)
        return {'treesitter', 'indent'}
      end,
    })

    -- キーマップ
    vim.keymap.set('n', 'zR', require('ufo').openAllFolds, { desc = 'UFO: 全て展開' })
    vim.keymap.set('n', 'zM', require('ufo').closeAllFolds, { desc = 'UFO: 全て折りたたむ' })
    vim.keymap.set('n', 'zp', require('ufo').peekFoldedLinesUnderCursor, { desc = 'UFO: プレビュー表示' })
  end,
}
