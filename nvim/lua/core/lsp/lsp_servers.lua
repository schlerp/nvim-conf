local lang_configs = require("core.langs.init")

-- several languages can share a server (e.g. ts_ls for typescript and svelte);
-- configure and enable each one once
local enabled = {}

for _, config in pairs(lang_configs) do
    for _, lsp_definition in ipairs(config.lsp_servers) do
        local lsp_name = lsp_definition.lsp_name
        if not enabled[lsp_name] then
            enabled[lsp_name] = true
            vim.lsp.config(lsp_name, lsp_definition.lsp_settings)
            local ok, err = pcall(vim.lsp.enable, lsp_name)
            if not ok then
                vim.notify(
                    ("Error enabling LSP %s: %s"):format(lsp_name, err),
                    vim.log.levels.ERROR
                )
            end
        end
    end
end
