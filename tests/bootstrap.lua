-- Run by `make deps` as `nvim --headless -l tests/bootstrap.lua`.
-- Starts a child Neovim with the real config (from the isolated .tests/ home
-- the Makefile sets up), then installs everything the integration specs need:
-- plugins at the versions in nvim/lazy-lock.json, Mason tools and parsers.

package.path = "tests/?.lua;" .. package.path
local child = require("child")

local nvim = child.start({ timeout = 600000, show_output = true })

local function step(name, ...)
    local args = { ... }
    local code = table.remove(args)
    io.stdout:write("==> " .. name .. "\n")
    local ok, err = pcall(nvim.lua, nvim, code, unpack(args))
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
    arg[1] == "update" and "update" or "restore",
    [[
    -- install plugins that are missing (new ones honour their `version`),
    -- then pin everything to the lockfile
    require("lazy").install({ wait = true, show = false })
    local lock = vim.fn.stdpath("config") .. "/lazy-lock.json"
    if ... == "update" then
        -- move every plugin to its newest allowed version and rewrite the lockfile
        require("lazy").update({ wait = true, show = false })
    elseif vim.uv.fs_stat(lock) then
        require("lazy").restore({ wait = true, show = false })
    end
    ]]
)

-- `plugins`/`update` stop here: plugin sources are all the type check needs,
-- and loading plugins runs their setup (parser installs, Mason, copilot, ...)
if arg[1] == "plugins" or arg[1] == "update" then
    nvim:stop()
    io.stdout:write("==> done (plugins only)\n")
    return
end

step(
    "load plugins",
    [[require("lazy").load({ plugins = vim.tbl_keys(require("lazy.core.config").plugins) })]]
)

-- blink.cmp downloads its prebuilt fuzzy matcher on first setup; fetch it now
-- so the first test run does not race the download
step(
    "blink.cmp fuzzy matcher",
    [[
    local ok, download = pcall(require, "blink.cmp.fuzzy.download")
    if not ok then return end
    local done, failure = false, nil
    download.ensure_downloaded(function(err)
        failure = err
        done = true
    end)
    vim.wait(300000, function() return done end, 200)
    if failure then error(failure) end
    ]]
)

-- install Mason tools (run_on_start is off in the config, so trigger it)
-- Installs each package directly (MasonToolsInstallSync hangs forever when a
-- name doesn't resolve). Unknown or failed packages are reported, not fatal:
-- the integration specs show what's missing.
local report = nvim:lua([[
    local registry = require("mason-registry")
    registry.refresh()
    local to_package = require("mason-lspconfig").get_mappings().lspconfig_to_package
    local names = require("core.lsp.mason_tools").packages(require("core.langs.init"), to_package)

    local lines, running = {}, 0
    for _, name in ipairs(names) do
        if not registry.has_package(name) then
            table.insert(lines, "unknown package: " .. name)
        else
            local pkg = registry.get_package(name)
            if not pkg:is_installed() then
                running = running + 1
                local stderr = {}
                local handle = pkg:install()
                handle:on("stderr", function(chunk) table.insert(stderr, chunk) end)
                handle:once("closed", function()
                    running = running - 1
                    if not pkg:is_installed() then
                        table.insert(lines, ("failed to install %s: %s"):format(
                            name, vim.trim(table.concat(stderr))))
                    end
                end)
            end
        end
    end
    if not vim.wait(900000, function() return running == 0 end, 500) then
        table.insert(lines, ("timed out with %d installs running"):format(running))
    end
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
