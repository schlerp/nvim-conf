-- Loaded by busted before every spec (see .busted).
-- Puts the repo's config on the runtimepath and Lua path so unit specs can
-- `require` config modules directly, without starting plugins.

local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local config_dir = root .. "/nvim"

vim.opt.rtp:prepend(config_dir)
package.path = table.concat({
    config_dir .. "/lua/?.lua",
    config_dir .. "/lua/?/init.lua",
    root .. "/tests/?.lua",
    package.path,
}, ";")

_G.TEST_ROOT = root
