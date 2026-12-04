return {
    -- LSP servers, Mason tools and completion (see core/lsp/)
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            require("core.lsp.init")
            require("core.diagnostics")
        end,
        dependencies = {
            { "williamboman/mason.nvim" },
            { "williamboman/mason-lspconfig.nvim" },
            { "WhoIsSethDaniel/mason-tool-installer.nvim" },
            { "hrsh7th/nvim-cmp" },
            { "hrsh7th/cmp-nvim-lsp" },
            { "onsails/lspkind.nvim" },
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
        event = "VeryLazy",
    },

    -- linters, from each language's `linters`
    {
        "mfussenegger/nvim-lint",
        config = function() require("core.configs.lint") end,
        event = "LspAttach",
    },

    -- formatters, from each language's `formatters`
    {
        "mhartington/formatter.nvim",
        config = function() require("core.configs.formatter") end,
        event = "LspAttach",
    },
}
