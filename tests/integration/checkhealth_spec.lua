-- :checkhealth for the core plugins should report no errors.

local child = require("child")

describe("checkhealth", function()
    local nvim

    before_each(function()
        nvim = child.start()
        -- health checks only exist for loaded plugins
        nvim:lua(
            [[require("lazy").load({ plugins = vim.tbl_keys(require("lazy.core.config").plugins) })]]
        )
    end)
    after_each(function() nvim:stop() end)

    for _, check in ipairs({ "lazy", "mason", "vim.lsp" }) do
        it(check .. " has no errors", function()
            local errors = nvim:lua(
                [[
                vim.cmd("checkhealth " .. ...)
                local errors = {}
                for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, -1, false)) do
                    if line:match("ERROR") then table.insert(errors, vim.trim(line)) end
                end
                return errors
                ]],
                check
            )
            assert.are.same({}, errors)
        end)
    end
end)
