return {
  'williamboman/mason.nvim',
  version = "1.11.0",
  dependencies = {
    {
      'williamboman/mason-lspconfig.nvim',
      version = "1.32.0",
    },
  },
  config = function()
    require("mason").setup()
    require("mason-lspconfig").setup{
      ensure_installed = {
        "pyright",
        "gopls",
      },
    }
    require("mason-lspconfig").setup_handlers {
      function(server_name)
        require("lspconfig")[server_name].setup {}
      end,
    }
  end,
}
