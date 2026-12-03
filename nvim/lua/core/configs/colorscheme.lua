require("everforest").setup({
    background = "hard",
})

-- these must be called after the setup function
-- we want dark mode
vim.o.background = "dark"

-- set the colour scheme to gruvbox
require("everforest").load()
