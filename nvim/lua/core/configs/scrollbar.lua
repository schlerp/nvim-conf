-- nvim-scrollbar v2 (v1 options are rejected at setup).
-- Only settings that differ from the defaults are listed.
require("scrollbar").setup({
    providers = {
        gitsigns = true,
        -- kept off to match the v1 setup (v1 search marks needed nvim-hlslens)
        search = false,
        marks = false,
    },
    scrollbar = {
        visibility = "active",
        thumb = { blend = 50 },
    },
})
