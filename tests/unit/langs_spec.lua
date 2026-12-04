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

-- fields of vim.lsp.Config / vim.lsp.ClientConfig (:h vim.lsp.Config)
local LSP_CONFIG_KEYS = {}
for _, key in ipairs({
    "cmd",
    "cmd_cwd",
    "cmd_env",
    "detached",
    "filetypes",
    "root_markers",
    "root_dir",
    "reuse_client",
    "settings",
    "init_options",
    "capabilities",
    "handlers",
    "commands",
    "on_init",
    "on_attach",
    "on_exit",
    "on_error",
    "before_init",
    "name",
    "offset_encoding",
    "flags",
    "trace",
    "workspace_folders",
    "workspace_required",
    "get_language_id",
}) do
    LSP_CONFIG_KEYS[key] = true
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

            -- lsp_settings goes straight into vim.lsp.config(); anything else
            -- (e.g. server settings at the top level) is silently ignored
            it("uses only vim.lsp.config keys in lsp_settings", function()
                for _, server in ipairs(def.lsp_servers) do
                    for key in pairs(server.lsp_settings) do
                        assert.is_true(
                            LSP_CONFIG_KEYS[key] == true,
                            ("%s: unknown key %q (server settings go under `settings`)"):format(
                                server.lsp_name,
                                key
                            )
                        )
                    end
                end
            end)

            it("lists filetypes as strings if set", function()
                if def.filetypes ~= nil then
                    assert.is_true(is_string_list(def.filetypes))
                    assert.is_true(#def.filetypes > 0)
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

    it("enables every built-in language when there is no config/langs.lua", function()
        local core_config = require("core.config")
        local saved = core_config.lang_config
        core_config.lang_config = nil
        package.loaded["core.langs.init"] = nil
        local ok, loaded = pcall(require, "core.langs.init")
        core_config.lang_config = saved
        package.loaded["core.langs.init"] = nil
        assert.is_true(ok, tostring(loaded))
        local names = vim.tbl_keys(loaded)
        table.sort(names)
        local expected = {}
        for _, module in ipairs(lang_modules()) do
            table.insert(expected, require("core.langs." .. module).lang_name)
        end
        table.sort(expected)
        assert.are.same(expected, names)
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
