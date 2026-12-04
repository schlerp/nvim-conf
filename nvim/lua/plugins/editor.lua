return {
    -- many plugins require this
    {
        "nvim-lua/plenary.nvim",
        event = "VeryLazy",
    },

    -- `main` branch: needs nvim 0.12+ and the tree-sitter CLI, and must not be
    -- lazy-loaded (its FileType autocmd has to exist before the first buffer)
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function() require("core.configs.treesitter") end,
        dependencies = {
            { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
        },
    },

    -- git signs, blame and hunks
    {
        "lewis6991/gitsigns.nvim",
        config = function() require("core.configs.gitsigns") end,
        event = "VeryLazy",
    },
}
