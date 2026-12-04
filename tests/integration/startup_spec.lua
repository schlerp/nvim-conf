-- Start the real config in a child Neovim and check it comes up cleanly.

local child = require("child")

describe("startup", function()
    local nvim

    before_each(function() nvim = child.start() end)
    after_each(function() nvim:stop() end)

    it("starts without errors", function()
        assert.are.equal("", nvim:lua("return vim.v.errmsg"))
        assert.are.same({}, nvim:notify_errors())
    end)

    it("installed every plugin in the spec", function()
        local missing = nvim:lua([[
            local missing = {}
            for name, plugin in pairs(require("lazy.core.config").plugins) do
                if not plugin._.installed then table.insert(missing, name) end
            end
            table.sort(missing)
            return missing
        ]])
        assert.are.same({}, missing)
    end)

    it("loads every plugin's config without errors", function()
        local failures = nvim:lua([[
            local failures = {}
            local lazy_config = require("lazy.core.config")
            for name in pairs(lazy_config.plugins) do
                local ok, err = pcall(require("lazy").load, { plugins = { name } })
                if not ok then table.insert(failures, name .. ": " .. tostring(err)) end
            end
            if vim.v.errmsg ~= "" then table.insert(failures, "errmsg: " .. vim.v.errmsg) end
            table.sort(failures)
            return failures
        ]])
        vim.list_extend(failures, nvim:notify_errors())
        assert.are.same({}, failures)
    end)

    it("can require every module in the config", function()
        local failures = nvim:lua([[
            local root = vim.fn.stdpath("config") .. "/lua/"
            local features = require("core.config").feature_config
            -- configs for optional plugins can only load when the feature is on
            local skip = {
                types = true,
                ["core.configs.kraken"] = not features.use_kraken,
                ["core.configs.copilot"] = not features.use_copilot,
                ["core.configs.scrollbar"] = not features.use_scrollbars,
                ["core.configs.alpha"] = not features.use_start_page,
            }
            local failures = {}
            for _, file in ipairs(vim.fn.globpath(root, "**/*.lua", false, true)) do
                local module = file:sub(#root + 1):gsub("%.lua$", ""):gsub("/init$", ""):gsub("/", ".")
                if not skip[module] then
                    local ok, err = pcall(require, module)
                    if not ok then table.insert(failures, module .. ": " .. tostring(err)) end
                end
            end
            table.sort(failures)
            return failures
        ]])
        assert.are.same({}, failures)
    end)

    it("defines the configured keymaps", function()
        local missing = nvim:lua([[
            local missing = {}
            for _, def in ipairs(require("core.config").keymap_config.keymaps) do
                local modes = type(def.mode) == "table" and def.mode or { def.mode }
                for _, mode in ipairs(modes) do
                    if vim.fn.maparg(def.keys, mode) == "" then
                        table.insert(missing, mode .. " " .. def.keys)
                    end
                end
            end
            return missing
        ]])
        assert.are.same({}, missing)
    end)
end)
