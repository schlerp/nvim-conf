-- ty is the type checker and language server (hover, completion, go-to);
-- ruff only lints, formats and organises imports.
---@type LanguageDefinition
local M = {
    lang_name = "python",

    -- run on save, in order
    formatters = {
        "ruff_organize_imports",
        "ruff_format",
    },

    linters = {},

    lsp_servers = {
        {
            lsp_name = "ty",
            -- https://docs.astral.sh/ty/reference/editor-settings/
            lsp_settings = {
                settings = {
                    ty = {
                        -- type check open files only; "workspace" checks the
                        -- whole project, which can be slow in large repos
                        diagnosticMode = "openFilesOnly",
                        -- ruff already reports syntax errors
                        showSyntaxErrors = false,
                    },
                },
            },
        },
        {
            lsp_name = "ruff",
            lsp_settings = {
                -- leave hover to ty, so there is one hover window, from ty
                on_attach = function(client)
                    client.server_capabilities.hoverProvider = false
                end,
            },
        },
    },
}

return M
