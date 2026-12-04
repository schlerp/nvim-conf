---@type LanguageDefinition
local M = {
    lang_name = "python",

    formatters = {
        "ruff_format",
    },

    linters = {},

    lsp_servers = {
        {
            lsp_name = "ty",
            lsp_settings = {},
        },
        {
            lsp_name = "ruff",
            lsp_settings = {},
        },
    },
}

return M
