local mason_tools = require("core.lsp.mason_tools")

local function lang(def)
    return vim.tbl_extend("keep", def, {
        lang_name = "x",
        formatters = {},
        linters = {},
        lsp_servers = {},
    })
end

describe("mason_tools.packages", function()
    it("collects linters, formatters, servers and extra_mason", function()
        local packages = mason_tools.packages({
            a = lang({
                formatters = { "stylua" },
                linters = { "luacheck" },
                lsp_servers = { { lsp_name = "lua_ls", lsp_settings = {} } },
                extra_mason = { "selene" },
            }),
        }, { lua_ls = "lua-language-server" })
        assert.are.same(
            { "lua-language-server", "luacheck", "selene", "stylua" },
            packages
        )
    end)

    it("includes extra_mason entries by name (regression: they were nil)", function()
        local packages = mason_tools.packages(
            { a = lang({ extra_mason = { "debugpy" } }) },
            {}
        )
        assert.are.same({ "debugpy" }, packages)
    end)

    it("removes duplicates shared between languages", function()
        local server = { lsp_name = "ts_ls", lsp_settings = {} }
        local packages = mason_tools.packages({
            ts = lang({ linters = { "eslint" }, lsp_servers = { server } }),
            svelte = lang({ linters = { "eslint" }, lsp_servers = { server } }),
        }, { ts_ls = "typescript-language-server" })
        assert.are.same({ "typescript-language-server" }, packages)
    end)

    it("maps conform formatter names to their Mason package", function()
        local packages = mason_tools.packages({
            py = lang({ formatters = { "ruff_organize_imports", "ruff_format" } }),
        }, {})
        assert.are.same({ "ruff" }, packages)
    end)

    it("leaves out tools Mason does not install", function()
        local packages = mason_tools.packages({
            rust = lang({ formatters = { "rustfmt" }, linters = { "eslint" } }),
        }, {})
        assert.are.same({}, packages)
    end)

    it("returns no nils or empty names for the real lang defs", function()
        local packages = mason_tools.packages(require("core.langs.init"), {})
        for _, name in ipairs(packages) do
            assert.are.equal("string", type(name))
            assert.is_true(#name > 0)
        end
    end)
end)
