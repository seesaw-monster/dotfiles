return {
  'hrsh7th/nvim-cmp',
  dependencies = {
    'hrsh7th/cmp-nvim-lsp',
    'hrsh7th/cmp-buffer',
  },
  config = function()
    -- Apply cmp-nvim-lsp capabilities to all LSP servers globally
    vim.lsp.config('*', {
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
    })

    vim.opt.completeopt = "menu,menuone"

    local cmp = require"cmp"
    cmp.setup({
      snippet = {
        expand = function(args)
          require('luasnip').lsp_expand(args.body)
        end,
      },
      mapping = cmp.mapping.preset.insert({
        ['<C-p>'] = cmp.mapping.select_prev_item(),
        ["<C-n>"] = cmp.mapping.select_next_item(),
        ["<C-l>"] = cmp.mapping.confirm({ select = true }),
      }),
      sources = cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "luasnip" },
        { name = "buffer" },
      }),
      preselect = cmp.PreselectMode.Item,
    })
  end,
}
