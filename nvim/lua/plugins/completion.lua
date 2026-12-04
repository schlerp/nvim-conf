return {
    {
        "saghen/blink.cmp",
        -- release tags ship a prebuilt fuzzy matcher
        version = "1.*",
        event = { "InsertEnter", "CmdlineEnter" },
        config = function() require("core.configs.blink") end,
    },
}
