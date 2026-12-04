-- Keymap definitions in config/keys.lua are plain data; check their shape so
-- a typo shows up here instead of as a startup error.

local valid_modes =
    { n = true, i = true, v = true, x = true, t = true, s = true, o = true, c = true }

local function modes_of(def)
    return type(def.mode) == "table" and def.mode or { def.mode }
end

local function all_keymaps()
    local keys = require("config.keys")
    local defs = {}
    for _, list in ipairs({ keys.keymaps, keys.terminal_keymaps }) do
        vim.list_extend(defs, list)
    end
    return defs
end

describe("keymap definitions", function()
    local defs = all_keymaps()

    it("loads at least one keymap", function() assert.is_true(#defs > 0) end)

    for i, def in ipairs(defs) do
        local label = ("#%d %s"):format(i, tostring(def.keys))
        it(label .. " has valid mode, keys and command", function()
            for _, mode in ipairs(modes_of(def)) do
                assert.is_true(
                    valid_modes[mode] == true,
                    "bad mode: " .. tostring(mode)
                )
            end
            assert.are.equal("string", type(def.keys))
            local kind = type(def.command)
            assert.is_true(kind == "string" or kind == "function", "bad command type")
            if def.opts ~= nil then assert.are.equal("table", type(def.opts)) end
        end)
    end
end)
