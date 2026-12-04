-- Completion (replaces nvim-cmp). The keymaps mirror the old cmp setup:
-- nothing is preselected, moving through the menu does not insert text,
-- <CR> accepts (the first item if none is selected), and <Tab> opens the
-- menu unless the cursor is at the start of the line or after whitespace.

--- true when the character before the cursor is a word character
local function has_word_before()
    local col = vim.api.nvim_win_get_cursor(0)[2]
    if col == 0 then return false end
    return vim.api.nvim_get_current_line():sub(col, col):match("%s") == nil
end

require("blink.cmp").setup({
    keymap = {
        preset = "none",
        ["<Up>"] = { "select_prev", "fallback" },
        ["<Down>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-u>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<C-e>"] = { "cancel", "fallback" },
        -- like cmp's confirm({ select = true }): accept the first item when
        -- nothing is selected (blink's "accept" only takes the selection)
        ["<CR>"] = {
            function(cmp)
                if not cmp.is_menu_visible() then return end
                if cmp.get_selected_item() then return cmp.accept() end
                return cmp.accept({ index = 1 })
            end,
            "fallback",
        },
        ["<Tab>"] = {
            "select_next",
            function(cmp)
                if has_word_before() then return cmp.show() end
            end,
            "fallback",
        },
        ["<S-Tab>"] = { "select_prev", "fallback" },
    },
    completion = {
        list = {
            selection = { preselect = false, auto_insert = false },
        },
        documentation = { auto_show = true },
    },
    sources = {
        default = { "lazydev", "lsp", "path", "buffer" },
        min_keyword_length = 2,
        providers = {
            -- Neovim API completion in Lua config files (was cmp's nvim_lua)
            lazydev = {
                name = "LazyDev",
                module = "lazydev.integrations.blink",
                score_offset = 100,
            },
        },
    },
    fuzzy = { implementation = "prefer_rust_with_warning" },
})
