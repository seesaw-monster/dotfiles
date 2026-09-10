-- smooth moving (accelerated-jk用プレースホルダー)
vim.api.nvim_set_keymap('n', '<leader>g', '', { noremap = true, silent = true })

-- Clipboard yank/paste (without setting clipboard=unnamedplus globally)
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
vim.keymap.set("n", "<leader>Y", '"+Y', { desc = "Yank line to clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>P", '"+P', { desc = "Paste from clipboard (before)" })

-- Copy current file's path relative to cwd to clipboard
-- (<leader>y is already a terminal mapping, so it can't double as a prefix here)
vim.keymap.set("n", "<leader>cp", function()
    local path = vim.fn.expand("%:.")
    if path == "" then
        vim.notify("無名バッファのためパスをコピーできません", vim.log.levels.WARN)
        return
    end
    vim.fn.setreg("+", path)
    vim.notify("パスをコピーしました: " .. path, vim.log.levels.INFO)
end, { desc = "Copy relative file path to clipboard" })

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
