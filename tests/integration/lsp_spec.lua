-- Open a fixture for each language and check its LSP servers attach.

local child = require("child")

local fixtures = TEST_ROOT .. "/tests/fixtures/"

-- language fixture -> LSP clients that should attach to it
local expected = {
    ["sample.py"] = { "ruff", "ty" },
    ["sample.lua"] = { "lua_ls" },
    ["sample.sh"] = { "bashls" },
}

local attached_clients = [[
    local names = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        table.insert(names, client.name)
    end
    table.sort(names)
    return names
]]

describe("lsp", function()
    local nvim

    before_each(function() nvim = child.start() end)
    after_each(function() nvim:stop() end)

    for fixture, servers in pairs(expected) do
        it(fixture .. " attaches " .. table.concat(servers, ", "), function()
            nvim:edit(fixtures .. fixture)
            local names = nvim:wait_for(
                ("local names = (function() %s end)(); return #names >= %d and names"):format(
                    attached_clients,
                    #servers
                ),
                30000
            )
            assert.are.same(servers, names or nvim:lua(attached_clients))
        end)
    end

    it("starts one client per server", function()
        nvim:edit(fixtures .. "sample.py")
        nvim:wait_for("return #vim.lsp.get_clients({ bufnr = 0 }) >= 2", 30000)
        local counts = nvim:lua([[
            local counts = {}
            for _, client in ipairs(vim.lsp.get_clients()) do
                counts[client.name] = (counts[client.name] or 0) + 1
            end
            return counts
        ]])
        for name, count in pairs(counts) do
            assert.are.equal(1, count, name .. " has " .. count .. " clients")
        end
    end)

    -- the Neovim runtime types come from lazydev (lua.lua no longer lists
    -- them): it answers lua_ls's workspace/configuration requests with a
    -- library that includes $VIMRUNTIME
    it("lazydev gives lua_ls the Neovim runtime library", function()
        nvim:edit(vim.env.XDG_CONFIG_HOME .. "/nvim/lua/core/set.lua")
        local library = nvim:wait_for(
            [[
            local client = vim.lsp.get_clients({ bufnr = 0, name = "lua_ls" })[1]
            local ok, workspace = pcall(require, "lazydev.workspace")
            if not client or not ok then return nil end
            local ws = workspace.get(client.id, client.root_dir)
            local lib = ws and vim.tbl_get(ws.settings or {}, "Lua", "workspace", "library")
            for _, path in ipairs(lib or {}) do
                if vim.startswith(vim.fs.normalize(path), vim.fs.normalize(vim.env.VIMRUNTIME)) then
                    return lib
                end
            end
            ]],
            30000
        )
        assert.is_not_nil(library, "VIMRUNTIME not in lazydev's lua_ls library")
    end)

    it("python hover comes from ty, not ruff", function()
        nvim:edit(fixtures .. "sample.py")
        local hover = nvim:wait_for(
            [[
            local by_name = {}
            for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
                by_name[client.name] = client.server_capabilities.hoverProvider and true or false
            end
            return by_name.ty ~= nil and by_name.ruff ~= nil and by_name
            ]],
            30000
        )
        assert.are.same({ ty = true, ruff = false }, hover)
    end)

    it("ty is configured to check the workspace and skip syntax errors", function()
        nvim:edit(fixtures .. "sample.py")
        local settings = nvim:wait_for(
            [[
            local client = vim.lsp.get_clients({ bufnr = 0, name = "ty" })[1]
            return client and client.settings.ty
            ]],
            30000
        )
        assert.are.same(
            { diagnosticMode = "workspace", showSyntaxErrors = false },
            settings
        )
    end)

    describe("ty across a project", function()
        local project = fixtures .. "pyproject/pkg/"

        -- references to greet() in a file that has never been opened
        it("finds references in files that are not open", function()
            nvim:edit(project .. "a.py")
            local files = nvim:wait_for(
                [[
                local client = vim.lsp.get_clients({ bufnr = 0, name = "ty" })[1]
                if not client then return nil end
                local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
                params.position = { line = 0, character = 4 } -- `greet`
                params.context = { includeDeclaration = false }
                local res = client:request_sync("textDocument/references", params, 5000, 0)
                local files = {}
                for _, loc in ipairs(res and res.result or {}) do
                    table.insert(files, vim.fn.fnamemodify(vim.uri_to_fname(loc.uri), ":t"))
                end
                return vim.tbl_contains(files, "b.py") and files or nil
                ]],
                30000
            )
            assert.is_not_nil(files, "no reference to greet() found in b.py")
        end)

        -- diagnosticMode = "workspace": errors in files that are not open
        it("reports type errors in files that are not open", function()
            nvim:edit(project .. "a.py")
            local message = nvim:wait_for(
                [[
                local b = vim.fn.bufadd(...)
                for _, d in ipairs(vim.diagnostic.get(b)) do
                    if d.source == "ty" then return d.message end
                end
                ]],
                30000,
                project .. "b.py"
            )
            assert.is_not_nil(message, "no ty diagnostic for unopened b.py")
        end)
    end)

    it("reports ty type errors in python", function()
        nvim:edit(fixtures .. "sample.py")
        local found = nvim:wait_for(
            [[
            for _, d in ipairs(vim.diagnostic.get(0)) do
                if d.source == "ty" then return d.message end
            end
            ]],
            30000
        )
        assert.is_not_nil(found, "no diagnostic from ty")
    end)
end)
