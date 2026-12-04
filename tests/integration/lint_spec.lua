-- Linters from the lang defs run on save for every filetype they cover.

local child = require("child")

local fixtures = TEST_ROOT .. "/tests/fixtures/"

describe("lint", function()
    local nvim

    before_each(function() nvim = child.start() end)
    after_each(function() nvim:stop() end)

    -- the bash lang def covers the "sh" filetype; shellcheck never ran before
    it("runs shellcheck on sh files", function()
        nvim:edit(fixtures .. "lint.sh")
        nvim:wait_for("return package.loaded['lint'] ~= nil", 30000)
        nvim:lua("vim.cmd('silent write')")
        local message = nvim:wait_for(
            [[
            -- nvim-lint's own namespace: bashls also reports shellcheck findings
            local ns = require("lint").get_namespace("shellcheck")
            local diagnostics = vim.diagnostic.get(0, { namespace = ns })
            return diagnostics[1] and diagnostics[1].message
            ]],
            15000
        )
        assert.is_not_nil(message, "no shellcheck diagnostic from nvim-lint")
    end)
end)
