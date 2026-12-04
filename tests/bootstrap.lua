-- Run by `make deps` as `nvim --headless -l tests/bootstrap.lua`.
-- Starts a child Neovim with the real config (from the isolated .tests/ home
-- the Makefile sets up), then installs everything the integration specs need:
-- plugins at the versions in nvim/lazy-lock.json, Mason tools and parsers.

package.path = "tests/?.lua;" .. package.path
local child = require("child")

local nvim = child.start({ timeout = 600000 })

local function step(name, code)
    io.stdout:write("==> " .. name .. "\n")
    local ok, err = pcall(nvim.lua, nvim, code)
    if not ok then
        io.stderr:write(
            "bootstrap step failed: " .. name .. "\n" .. tostring(err) .. "\n"
        )
        nvim:stop()
        os.exit(1)
    end
end

-- install/restore plugins, pinned by the lockfile when it exists
step(
    "plugins",
    [[
    local lock = vim.fn.stdpath("config") .. "/lazy-lock.json"
    if vim.uv.fs_stat(lock) then
        require("lazy").restore({ wait = true, show = false })
    else
        require("lazy").sync({ wait = true, show = false })
    end
    require("lazy").load({ plugins = vim.tbl_keys(require("lazy.core.config").plugins) })
    ]]
)

if arg[1] == "plugins" then
    nvim:stop()
    io.stdout:write("==> done (plugins only)\n")
    return
end

-- install Mason tools (run_on_start is off in the config, so trigger it)
-- Installs each package directly (MasonToolsInstallSync hangs forever when a
-- name doesn't resolve). Unknown or failed packages are reported, not fatal:
-- the integration specs show what's missing.
local report = nvim:lua([[
    local registry = require("mason-registry")
    registry.refresh()
    local to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package

    local names, seen = {}, {}
    local function add(name)
        if name and not seen[name] then
            seen[name] = true
            table.insert(names, name)
        end
    end
    for _, def in pairs(require("core.langs.init")) do
        for _, tool in ipairs(def.linters) do add(tool) end
        for _, tool in ipairs(def.formatters) do add(tool) end
        for _, server in ipairs(def.lsp_servers) do add(to_package[server.lsp_name] or server.lsp_name) end
        for _, tool in ipairs(def.extra_mason or {}) do add(tool) end
    end

    local lines, pending = {}, {}
    for _, name in ipairs(names) do
        if not registry.has_package(name) then
            table.insert(lines, "unknown package: " .. name)
        else
            local pkg = registry.get_package(name)
            if not pkg:is_installed() then
                pkg:install()
                pending[name] = pkg
            end
        end
    end
    vim.wait(900000, function()
        for name, pkg in pairs(pending) do
            if pkg:is_installed() then
                pending[name] = nil
            elseif not pkg:is_installing() then
                table.insert(lines, "failed to install: " .. name)
                pending[name] = nil
            end
        end
        return next(pending) == nil
    end, 1000)
    for name in pairs(pending) do table.insert(lines, "timed out: " .. name) end
    return lines
]])
io.stdout:write("==> mason tools\n")
for _, line in ipairs(report) do
    io.stdout:write("    warning: " .. line .. "\n")
end

-- install treesitter parsers synchronously
step(
    "treesitter parsers",
    [[
    local langs = {}
    for _, def in pairs(require("core.langs.init")) do
        table.insert(langs, def.treesitter_lang or def.lang_name)
    end
    local ok, ts = pcall(require, "nvim-treesitter")
    if ok and type(ts.install) == "function" then
        -- nvim-treesitter `main` branch
        ts.install(langs):wait(600000)
    else
        -- nvim-treesitter `master` branch
        vim.cmd("TSInstallSync " .. table.concat(langs, " "))
    end
    ]]
)

nvim:stop()
io.stdout:write("==> done\n")
