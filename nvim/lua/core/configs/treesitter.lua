-- nvim-treesitter `main` branch: it only installs parsers and queries.
-- Highlighting and indent are switched on per buffer below, and text objects
-- come from nvim-treesitter-textobjects (also `main`).
local lang_configs = require("core.langs.init")

-- filetypes where treesitter indent is worse than the built-in indent
local no_ts_indent = { python = true, yaml = true }

local parsers = {}
for _, config in pairs(lang_configs) do
    local parser = config.treesitter_lang or config.lang_name
    if config.treesitter_lang ~= nil then
        vim.treesitter.language.register(parser, config.lang_name)
    end
    table.insert(parsers, parser)
end

-- async, and a no-op for parsers that are already installed
require("nvim-treesitter").install(parsers)

-- start treesitter for any buffer whose filetype has a parser installed
-- (same as `highlight.enable = true` on the old branch)
vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
    callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang or not vim.treesitter.language.add(lang) then return end
        if not pcall(vim.treesitter.start, args.buf, lang) then return end
        if not no_ts_indent[args.match] then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

require("nvim-treesitter-textobjects").setup({
    select = {
        -- jump forward to the next text object, like targets.vim
        lookahead = true,
        selection_modes = {
            ["@parameter.outer"] = "v", -- charwise
            ["@function.outer"] = "V", -- linewise
            ["@class.outer"] = "<c-v>", -- blockwise
        },
        include_surrounding_whitespace = true,
    },
})

local select = function(query, group)
    return function()
        require("nvim-treesitter-textobjects.select").select_textobject(
            query,
            group or "textobjects"
        )
    end
end

for keys, def in pairs({
    af = { "@function.outer", desc = "Select outer function" },
    ["if"] = { "@function.inner", desc = "Select inner function" },
    ac = { "@class.outer", desc = "Select outer class" },
    ic = { "@class.inner", desc = "Select inner part of a class region" },
    as = { "@local.scope", "locals", desc = "Select language scope" },
}) do
    vim.keymap.set({ "x", "o" }, keys, select(def[1], def[2]), { desc = def.desc })
end

vim.keymap.set(
    "n",
    "<leader>a",
    function() require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner") end,
    { desc = "Swap parameter with next" }
)
vim.keymap.set(
    "n",
    "<leader>A",
    function()
        require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
    end,
    { desc = "Swap parameter with previous" }
)
