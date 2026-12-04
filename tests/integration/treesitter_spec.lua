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

    it("uses treesitter indent except for python", function()
        nvim:edit(fixtures .. "sample.lua")
        assert.matches("nvim%-treesitter", nvim:lua("return vim.bo.indentexpr"))
        nvim:edit(fixtures .. "sample.py")
        assert.not_matches("nvim%-treesitter", nvim:lua("return vim.bo.indentexpr"))
    end)

    it("maps the text object and swap keys", function()
        local missing = nvim:lua([[
            local missing = {}
            for _, m in ipairs({
                { "x", "af" }, { "o", "if" }, { "x", "ac" }, { "o", "ic" }, { "x", "as" },
                { "n", "<leader>a" }, { "n", "<leader>A" },
            }) do
                if vim.fn.maparg(m[2], m[1]) == "" then table.insert(missing, m[1] .. " " .. m[2]) end
            end
            return missing
        ]])
        assert.are.same({}, missing)
    end)

    it("selects a function with vaf", function()
        nvim:edit(fixtures .. "sample.lua")
        local selected = nvim:lua([[
            vim.api.nvim_win_set_cursor(0, { 3, 20 })
            vim.cmd("normal vaf")
            vim.cmd("normal! \27")
            return { vim.fn.line("'<"), vim.fn.line("'>") }
        ]])
        -- include_surrounding_whitespace pulls in the blank line after it
        assert.are.same({ 3, 4 }, selected)
    end)
end)
