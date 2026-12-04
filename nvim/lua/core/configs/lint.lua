local lang_configs = require("core.langs.init")

-- nvim-lint is keyed by filetype; a language can cover several (bash -> sh)
local linters_by_ft = {}
for _, config in pairs(lang_configs) do
    if #config.linters > 0 then
        for _, filetype in ipairs(config.filetypes or { config.lang_name }) do
            linters_by_ft[filetype] = config.linters
        end
    end
end

require("lint").linters_by_ft = linters_by_ft

vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("lint", { clear = true }),
    callback = function() require("lint").try_lint() end,
})
