local features = require("core.config").feature_config or {}

return {
    -- colour scheme
    {
        "neanias/everforest-nvim",
        lazy = false,
        priority = 1000,
        config = function() require("core.configs.colorscheme") end,
    },

    -- snacks: picker, notifier, gitbrowse, gh, indent guides, words, ...
    {
        "folke/snacks.nvim",
        priority = 1000,
        lazy = false,
        config = function() require("core.configs.snacks") end,
    },

    -- noice (cmdline, messages and LSP hover UI)
    {
        "folke/noice.nvim",
        event = "VeryLazy",
        config = function() require("core.configs.noice") end,
        dependencies = { "MunifTanjim/nui.nvim" },
    },

    -- status line
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function() require("core.configs.lualine") end,
        event = "VeryLazy",
    },

    -- diagnostics list
    {
        "folke/trouble.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function() require("trouble").setup({}) end,
        event = "VeryLazy",
    },

    -- start page
    {
        "goolord/alpha-nvim",
        enabled = features.use_start_page == true,
        config = function() require("core.configs.alpha") end,
    },

    -- scrollbars
    {
        "petertriho/nvim-scrollbar",
        enabled = features.use_scrollbars == true,
        config = function() require("core.configs.scrollbar") end,
        event = "LspAttach",
    },
}
