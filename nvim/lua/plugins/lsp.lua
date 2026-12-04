return {
    -- LSP servers and Mason tools (see core/lsp/)
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("core.lsp.init")
            require("core.diagnostics")
        end,
        dependencies = {
            { "mason-org/mason.nvim" },
            { "mason-org/mason-lspconfig.nvim" },
            { "WhoIsSethDaniel/mason-tool-installer.nvim" },
            -- loaded first so its LSP capabilities apply to every server
            { "saghen/blink.cmp" },
        },
    },

    -- Neovim/plugin types for lua_ls when editing Lua
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                -- load luvit types when the `vim.uv` word is found
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
            },
            enabled = function(_root_dir)
                return vim.g.lazydev_enabled == nil and true or vim.g.lazydev_enabled
            end,
        },
    },

    -- linters, from each language's `linters`
    {
        "mfussenegger/nvim-lint",
        config = function() require("core.configs.lint") end,
        event = "LspAttach",
    },

    -- format on save, from each language's `formatters`
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = { "ConformInfo", "Format" },
        config = function() require("core.configs.conform") end,
    },
}
