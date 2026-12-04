-- Every built-in language definition must load and have the shape described
-- by `LanguageDefinition` in nvim/lua/types.lua.

local lang_dir = TEST_ROOT .. "/nvim/lua/core/langs"

local function lang_modules()
    local names = {}
    for name, kind in vim.fs.dir(lang_dir) do
        if kind == "file" and name:match("%.lua$") and name ~= "init.lua" then
            table.insert(names, (name:gsub("%.lua$", "")))
        end
    end
    table.sort(names)
    return names
end

local function is_string_list(value)
    if type(value) ~= "table" then return false end
    for _, item in ipairs(value) do
        if type(item) ~= "string" then return false end
    end
    return #value == vim.tbl_count(value)
end

describe("language definitions", function()
    for _, module in ipairs(lang_modules()) do
        describe(module, function()
            local def = require("core.langs." .. module)

            it("has a lang_name", function()
                assert.are.equal("string", type(def.lang_name))
                assert.is_true(#def.lang_name > 0)
            end)

            it("lists formatters and linters as strings", function()
                assert.is_true(is_string_list(def.formatters), "formatters")
                assert.is_true(is_string_list(def.linters), "linters")
            end)

            it("has well-formed lsp_servers", function()
                assert.are.equal("table", type(def.lsp_servers))
                for _, server in ipairs(def.lsp_servers) do
                    assert.are.equal("string", type(server.lsp_name))
                    assert.are.equal("table", type(server.lsp_settings))
                end
            end)

            it("lists extra_mason as strings if set", function()
                if def.extra_mason ~= nil then
                    assert.is_true(is_string_list(def.extra_mason))
                end
            end)
        end)
    end

    it("enables only languages that exist", function()
        local available = {}
        for _, module in ipairs(lang_modules()) do
            available[module] = true
        end
        for _, lang in ipairs(require("config.langs").enabled_langs) do
            assert.is_true(available[lang] == true, "unknown enabled lang: " .. lang)
        end
    end)

    it("loads the enabled languages keyed by lang_name", function()
        local loaded = require("core.langs.init")
        for name, def in pairs(loaded) do
            assert.are.equal(name, def.lang_name)
        end
        assert.is_not_nil(loaded.python)
        assert.is_not_nil(loaded.lua)
    end)
end)
