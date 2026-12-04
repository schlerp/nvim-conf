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
                        -- type check every file in the project, not only open
                        -- ones (go-to-references searches the project either way)
                        diagnosticMode = "workspace",
                        -- ruff already reports syntax errors
                        showSyntaxErrors = false,
                    },
                },
                -- Neovim only pulls workspace diagnostics when asked, and ty
                -- answers with open files only until it has read the settings
                -- above (it sends no refresh/progress to say so): pull on
                -- attach, retry shortly after, then on python saves/buffer enters
                on_attach = function(client)
                    local function pull()
                        if client:is_stopped() then return end
                        vim.lsp.buf.workspace_diagnostics({ client_id = client.id })
                    end
                    for _, delay in ipairs({ 0, 1000, 3000 }) do
                        vim.defer_fn(pull, delay)
                    end
                    vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter" }, {
                        group = vim.api.nvim_create_augroup(
                            "ty_workspace_diagnostics_" .. client.id,
                            { clear = true }
                        ),
                        pattern = "*.py",
                        callback = pull,
                    })
                end,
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
