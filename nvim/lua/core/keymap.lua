local config = require("core.config")

-- setup the keymaps
for _, key_def in ipairs(config.keymap_config.keymaps) do
    vim.keymap.set(key_def.mode, key_def.keys, key_def.command, key_def.opts)
end

-- terminal keymaps, set per terminal buffer (they use `buffer = 0`)
vim.api.nvim_create_autocmd("TermOpen", {
    group = vim.api.nvim_create_augroup("terminal_keymaps", { clear = true }),
    pattern = "term://*",
    callback = function()
        for _, key_def in ipairs(config.keymap_config.terminal_keymaps) do
            vim.keymap.set(key_def.mode, key_def.keys, key_def.command, key_def.opts)
        end
    end,
})
