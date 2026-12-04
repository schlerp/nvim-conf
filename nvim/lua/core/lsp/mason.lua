local lang_configs = require("core.langs.init")

require("mason").setup({
    ui = {
        border = "rounded",
        icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
        },
    },
    log_level = vim.log.levels.WARN,
})

-- Map lspconfig server names (lua_ls, ts_ls, ...) to Mason package names.
-- mason-lspconfig's setup() is deliberately not called: it would enable
-- servers itself and duplicate the ones core.lsp.lsp_servers enables (#96).
local lsp_to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package

require("mason-tool-installer").setup({
    ensure_installed = require("core.lsp.mason_tools").packages(
        lang_configs,
        lsp_to_package
    ),
    auto_update = true,
    run_on_start = false,
})
