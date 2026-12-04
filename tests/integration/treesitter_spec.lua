-- Parsers for the fixture languages are installed and highlighting starts.

local child = require("child")

local fixtures = TEST_ROOT .. "/tests/fixtures/"

describe("treesitter", function()
    local nvim

    before_each(function() nvim = child.start() end)
    after_each(function() nvim:stop() end)

    for _, fixture in ipairs({ "sample.py", "sample.lua", "sample.sh" }) do
        it("parses and highlights " .. fixture, function()
            nvim:edit(fixtures .. fixture)
            local active = nvim:wait_for(
                [[
                local ok, parser = pcall(vim.treesitter.get_parser, 0)
                if not ok or not parser then return false end
                parser:parse()
                return vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()] ~= nil
                ]],
                15000
            )
            assert.is_true(active == true, "treesitter not active for " .. fixture)
        end)
    end
end)
