-- Builds the list of Mason packages the enabled languages need.
-- Pure (no plugin requires) so it can be unit tested.
local M = {}

-- tools named in lang defs that Mason does not install:
--  rustfmt ships with the Rust toolchain (rustup component add rustfmt)
--  eslint runs from the project's node_modules (nvim-lint finds it there)
M.external_tools = {
    rustfmt = true,
    eslint = true,
}

-- conform formatter names that come from a differently named Mason package
M.tool_packages = {
    ruff_format = "ruff",
    ruff_organize_imports = "ruff",
    ruff_fix = "ruff",
}

---@param lang_configs table<string, LanguageDefinition>
---@param lsp_to_package table<string, string> lspconfig name -> Mason package
---@return string[] packages sorted, without duplicates
function M.packages(lang_configs, lsp_to_package)
    local seen, packages = {}, {}
    local function add(name)
        name = M.tool_packages[name] or name
        if name and not seen[name] and not M.external_tools[name] then
            seen[name] = true
            table.insert(packages, name)
        end
    end
    for _, config in pairs(lang_configs) do
        for _, tool in ipairs(config.linters) do
            add(tool)
        end
        for _, tool in ipairs(config.formatters) do
            add(tool)
        end
        for _, server in ipairs(config.lsp_servers) do
            add(lsp_to_package[server.lsp_name] or server.lsp_name)
        end
        for _, tool in ipairs(config.extra_mason or {}) do
            add(tool)
        end
    end
    table.sort(packages)
    return packages
end

return M
