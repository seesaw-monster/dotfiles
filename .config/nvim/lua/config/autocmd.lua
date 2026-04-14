-- Switch to English input on startup and when leaving insert mode
local function switch_to_english()
  if vim.fn.executable('macism') == 1 then
    vim.fn.system('macism com.apple.keylayout.ABC')
  end
end

vim.api.nvim_create_autocmd({ 'VimEnter', 'InsertLeave' }, {
  callback = switch_to_english,
  desc = 'Switch to English input on startup and leaving insert mode',
})

-- disable automatic formatting in text files e.g.) .md
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "text", "markdown" },
  callback = function()
    vim.opt_local.textwidth = 0
  end,
})

-- don't continue comment line
vim.api.nvim_command('autocmd FileType * setlocal formatoptions-=c formatoptions-=o')

vim.opt.formatoptions:remove('c')
vim.opt.formatoptions:remove('r')
vim.opt.formatoptions:remove('o')

-- Close special windows automatically when quitting
vim.api.nvim_create_autocmd('QuitPre', {
  callback = function()
    local current_win = vim.api.nvim_get_current_win()
    -- Count normal buffer windows (excluding current window)
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if win ~= current_win then
        local buf = vim.api.nvim_win_get_buf(win)
        -- Empty buftype means normal buffer
        if vim.bo[buf].buftype == '' then
					return
        end
      end
    end

    -- If no other normal buffer windows exist, close all other windows
    vim.cmd.only({ bang = true })
  end,
  desc = 'Close all special windows and quit Neovim',
})
