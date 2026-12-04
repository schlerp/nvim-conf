-- Neovim runtime and plugin types come from lazydev.nvim (plugins/lsp.lua),
-- which adds them to lua_ls only when editing Neovim config/plugin code.
---@type LanguageDefinition
local M = {
    lang_name = "lua",

    formatters = {
        "stylua",
    },

    linters = {
        "luacheck",
    },

    lsp_servers = {
        {
            lsp_name = "lua_ls",

            lsp_settings = {
                settings = {
                    Lua = {
                        diagnostics = {
                            globals = { "vim" },
                        },
                        telemetry = {
                            enable = false,
                        },
                        runtime = {
                            version = "LuaJIT",
                        },
                        workspace = {
                            checkThirdParty = false,
                        },
                    },
                },
            },
        },
    },
}

return M
