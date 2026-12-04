-- Format on save with conform.nvim, using each language's `formatters`
-- (conform formatter names) for every filetype it covers.
local lang_configs = require("core.langs.init")

local formatters_by_ft = {}
for _, config in pairs(lang_configs) do
    if #config.formatters > 0 then
        -- trim trailing whitespace after the language's own formatters
        local formatters =
            vim.list_extend(vim.deepcopy(config.formatters), { "trim_whitespace" })
        for _, filetype in ipairs(config.filetypes or { config.lang_name }) do
            formatters_by_ft[filetype] = formatters
        end
    end
end

require("conform").setup({
    formatters_by_ft = formatters_by_ft,
    -- only filetypes with formatters are formatted; no LSP formatting fallback
    default_format_opts = { lsp_format = "never" },
    format_on_save = function(bufnr)
        if formatters_by_ft[vim.bo[bufnr].filetype] == nil then return end
        return { timeout_ms = 3000 }
    end,
})

-- :Format formats the buffer (or the selected lines)
vim.api.nvim_create_user_command("Format", function(args)
    local range
    if args.count ~= -1 then
        local end_line =
            vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = { start = { args.line1, 0 }, ["end"] = { args.line2, end_line:len() } }
    end
    require("conform").format({ async = true, range = range })
end, { range = true, desc = "Format buffer with conform.nvim" })
