local config = require("core.config")
local utils = require("core.utils")
local M = {}

--- Every built-in language: one file per language in this directory.
---@return string[]
local function builtin_langs()
    local langs = {}
    for _, file in ipairs(vim.api.nvim_get_runtime_file("lua/core/langs/*.lua", true)) do
        local name = vim.fn.fnamemodify(file, ":t:r")
        if name ~= "init" and not vim.tbl_contains(langs, name) then
            table.insert(langs, name)
        end
    end
    table.sort(langs)
    return langs
end

-- without a config/langs.lua, enable every built-in language
local lang_config = config.lang_config
    or { enabled_langs = builtin_langs(), custom_lang_defs = {} }

-- load the builtin languages that have been enabled
for _, value in ipairs(lang_config.enabled_langs) do
    local this_lang_config = utils.try_import_module("core.langs." .. value)
    if this_lang_config ~= nil then M[this_lang_config.lang_name] = this_lang_config end
end

-- load any custom language definitions
for _, value in ipairs(lang_config.custom_lang_defs or {}) do
    M[value.lang_name] = value
end

return M
