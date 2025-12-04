-- macOS ダークモード自動切り替え
return {
  'folke/tokyonight.nvim',
  dependencies = { 'rebelot/kanagawa.nvim' },
  priority = 1000,
  lazy = false,
  config = function()
    local current_mode

    local function read_macos_mode()
      local uname = vim.loop.os_uname()
      if not uname or uname.sysname ~= 'Darwin' then
        return 'dark'
      end

      local output = vim.fn.systemlist({ 'defaults', 'read', '-g', 'AppleInterfaceStyle' })
      if vim.v.shell_error == 0 then
        local first = output[1] or ''
        if first:lower():find('dark', 1, true) then
          return 'dark'
        end
      end

      return 'light'
    end

    local function apply_mode(mode)
      if current_mode == mode then
        return
      end

      current_mode = mode

      if mode == 'light' then
        vim.o.background = 'light'
        local ok, err = pcall(vim.cmd.colorscheme, 'kanagawa')
        if not ok then
          vim.notify('colorscheme: kanagawa の適用に失敗しました: ' .. err, vim.log.levels.ERROR)
        end
      else
        vim.o.background = 'dark'
        local ok, err = pcall(vim.cmd.colorscheme, 'tokyonight-moon')
        if not ok then
          vim.notify('colorscheme: tokyonight-moon の適用に失敗しました: ' .. err, vim.log.levels.ERROR)
        end
      end
    end

    local function refresh_mode()
      local mode = read_macos_mode()
      apply_mode(mode)
    end

    -- 初回実行
    refresh_mode()

    -- 自動切り替え設定
    local group = vim.api.nvim_create_augroup('nvim_colorscheme_macos', { clear = true })
    vim.api.nvim_create_autocmd({ 'VimEnter', 'FocusGained' }, {
      group = group,
      callback = function()
        refresh_mode()
      end,
      desc = 'macOS のダークモードに応じて colorscheme を更新する',
    })
  end,
}
