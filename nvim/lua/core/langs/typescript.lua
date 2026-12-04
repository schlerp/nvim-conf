---@type LanguageDefinition
local M = {
    lang_name = "typescript",

    filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },

    formatters = { "prettier" },

    linters = {
        "eslint",
    },

    lsp_servers = {
        {
            lsp_name = "ts_ls",
            lsp_settings = {},
        },
    },
}

return M
