-- smooth moving (accelerated-jk用プレースホルダー)
vim.api.nvim_set_keymap('n', '<leader>g', '', { noremap = true, silent = true })

-- Uppercase conversion in insert mode
vim.keymap.set("i", "<C-u>",
    function()
        local line = vim.fn.getline(".")
        local col = vim.fn.getpos(".")[3]
        local substring = line:sub(1, col - 1)
        local result = vim.fn.matchstr(substring, [[\v<(\k(<)@!)*$]])
        return "<C-w>" .. result:upper()
    end,
    {expr = true}
)
