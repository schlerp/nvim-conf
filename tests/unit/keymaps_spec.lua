-- Keymap definitions in config/keys.lua are plain data; check their shape so
-- a typo shows up here instead of as a startup error.

local valid_modes =
    { n = true, i = true, v = true, x = true, t = true, s = true, o = true, c = true }

-- options accepted by vim.keymap.set (:h vim.keymap.set, :h nvim_set_keymap)
local valid_opts = {
    buffer = true,
    desc = true,
    expr = true,
    noremap = true,
    nowait = true,
    remap = true,
    replace_keycodes = true,
    script = true,
    silent = true,
    unique = true,
    callback = true,
}

-- keys a definition may have; anything else is a typo or a misplaced option
local valid_fields = { mode = true, keys = true, command = true, opts = true }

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

        it(label .. " has no misplaced fields or unknown opts", function()
            for field in pairs(def) do
                assert.is_true(valid_fields[field] == true, "unknown field: " .. field)
            end
            for opt in pairs(def.opts or {}) do
                assert.is_true(valid_opts[opt] == true, "unknown opt: " .. opt)
            end
        end)
    end

    -- the same keys mapped twice in one mode: the later one silently wins
    it("maps each key sequence once per mode", function()
        local seen, dupes = {}, {}
        for _, def in ipairs(require("config.keys").keymaps) do
            for _, mode in ipairs(modes_of(def)) do
                local id = mode .. " " .. def.keys
                if seen[id] then table.insert(dupes, id) end
                seen[id] = true
            end
        end
        assert.are.same({}, dupes)
    end)

    -- `<leader>gb` next to `<leader>gbb` makes the shorter map wait for
    -- 'timeoutlen' before it fires
    it("has no map that is a prefix of another in the same mode", function()
        local by_mode = {}
        for _, def in ipairs(require("config.keys").keymaps) do
            for _, mode in ipairs(modes_of(def)) do
                by_mode[mode] = by_mode[mode] or {}
                table.insert(by_mode[mode], def.keys)
            end
        end
        local clashes = {}
        for mode, list in pairs(by_mode) do
            for _, a in ipairs(list) do
                for _, b in ipairs(list) do
                    if a ~= b and vim.startswith(b, a) then
                        table.insert(
                            clashes,
                            ("%s: %s is a prefix of %s"):format(mode, a, b)
                        )
                    end
                end
            end
        end
        table.sort(clashes)
        assert.are.same({}, clashes)
    end)
end)
