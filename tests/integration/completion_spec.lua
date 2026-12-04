-- Completion (blink.cmp) is set up with the old nvim-cmp key behaviour.

local child = require("child")

local fixtures = TEST_ROOT .. "/tests/fixtures/"

describe("completion", function()
    local nvim

    before_each(function()
        nvim = child.start()
        nvim:edit(fixtures .. "sample.lua")
        nvim:wait_for("return #vim.lsp.get_clients({ bufnr = 0 }) > 0", 30000)
        -- blink loads on InsertEnter and finishes setting up asynchronously
        nvim:lua([[vim.api.nvim_exec_autocmds("InsertEnter", {})]])
        nvim:wait_for([[return vim.fn.maparg("<CR>", "i") ~= ""]], 60000)
    end)
    after_each(function() nvim:stop() end)

    it("loads blink.cmp and no nvim-cmp", function()
        local loaded = nvim:lua([[
            return { blink = package.loaded["blink.cmp"] ~= nil, cmp = package.loaded["cmp"] ~= nil }
        ]])
        assert.are.same({ blink = true, cmp = false }, loaded)
    end)

    it("advertises blink's completion capabilities to LSP servers", function()
        local snippet = nvim:lua([[
            local client = vim.lsp.get_clients({ bufnr = 0 })[1]
            return vim.tbl_get(client.capabilities, "textDocument", "completion",
                "completionItem", "snippetSupport")
        ]])
        assert.is_true(snippet == true)
    end)

    it("maps the insert-mode completion keys", function()
        local missing = nvim:lua([[
            local missing = {}
            local maps = {}
            for _, m in ipairs(vim.api.nvim_buf_get_keymap(0, "i")) do maps[m.lhs] = true end
            for _, m in ipairs(vim.api.nvim_get_keymap("i")) do maps[m.lhs] = true end
            for _, lhs in ipairs({ "<Tab>", "<S-Tab>", "<CR>", "<C-E>", "<C-N>", "<C-P>", "<Up>", "<Down>" }) do
                if not maps[lhs] then table.insert(missing, lhs) end
            end
            return missing
        ]])
        assert.are.same({}, missing)
    end)

    -- types real keys in insert mode (blink also opens the menu while typing)
    it("typing a word offers matching items", function()
        nvim:lua([[
            local keys = vim.api.nvim_replace_termcodes("Goretu<Tab>", true, false, true)
            vim.api.nvim_feedkeys(keys, "t", false)
        ]])
        local labels = nvim:wait_for(
            [[
            local cmp = require("blink.cmp")
            if not cmp.is_menu_visible() then return nil end
            local labels = {}
            for _, item in ipairs(cmp.get_items() or {}) do table.insert(labels, item.label) end
            return vim.tbl_contains(labels, "return") and labels or nil
            ]],
            15000
        )
        assert.is_not_nil(labels, "completion menu did not offer 'return'")
    end)

    it("<Tab> at the start of a line inserts a tab instead", function()
        local result = nvim:lua([[
            local keys = vim.api.nvim_replace_termcodes("Go<Tab><Esc>", true, false, true)
            vim.api.nvim_feedkeys(keys, "tx", false)
            return { line = vim.api.nvim_get_current_line(), menu = require("blink.cmp").is_menu_visible() }
        ]])
        assert.are.same({ line = "    ", menu = false }, result)
    end)
end)
