local features = require("core.config").feature_config or {}

-- `enabled` (not `cond`) so turned-off plugins are not installed at all
return {
    {
        "zbirenbaum/copilot.lua",
        enabled = features.use_copilot == true,
        event = "LspAttach",
        config = function() require("core.configs.copilot") end,
    },
    {
        "folke/sidekick.nvim",
        enabled = features.use_copilot == true,
        opts = {
            cli = {
                mux = {
                    backend = "tmux",
                    enabled = true,
                },
            },
        },
    },
    {
        -- private repo: only installed when USE_KRAKEN is set
        "octoenergy/kraken.nvim",
        enabled = features.use_kraken == true,
        config = function() require("core.configs.kraken") end,
        event = "LspAttach",
    },
}
