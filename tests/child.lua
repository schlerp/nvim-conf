-- Drive a child Neovim that loads the real config, over RPC.
--
-- The Makefile points XDG_CONFIG_HOME at .tests/config (where nvim/ is
-- symlinked in) and the other XDG dirs at .tests/, so the child starts with
-- this repo's config and its own plugin/Mason install.

local M = {}

---@class TestChild
---@field chan integer
---@field timeout integer
local Child = {}
Child.__index = Child

-- In an --embed child, stdout is the RPC channel. lazy.nvim prints install
-- progress with io.write when no UI is attached, which corrupts the channel
-- and leaves the parent waiting forever; send io.write to stderr instead.
local REDIRECT_IO_WRITE = "lua io.write = function(...) return io.stderr:write(...) end"

---@param opts? { timeout?: integer, env?: table<string, string>, show_output?: boolean }
---@return TestChild
function M.start(opts)
    opts = opts or {}
    local chan = vim.fn.jobstart(
        { "nvim", "--embed", "--headless", "--cmd", REDIRECT_IO_WRITE },
        {
            rpc = true,
            env = opts.env,
            -- show_output: pass the child's stderr (e.g. lazy's progress) through
            on_stderr = opts.show_output and function(_, data)
                local text = table.concat(data, "\n")
                if text ~= "" then io.stderr:write(text) end
            end or nil,
        }
    )
    assert(chan > 0, "failed to start child nvim")
    local self = setmetatable({ chan = chan, timeout = opts.timeout or 60000 }, Child)
    -- the first request blocks until startup (init.lua) has finished
    self:lua("return true")
    -- no UI attaches in a headless child, so fire UIEnter ourselves: lazy.nvim
    -- waits for it before loading `event = "VeryLazy"` plugins
    self:lua([[
        vim.api.nvim_exec_autocmds("UIEnter", {})
        vim.wait(1000, function() return package.loaded["lazy.core.handler.event"] ~= nil end)
        vim.wait(300)
    ]])
    return self
end

--- Error-level messages from `vim.notify` (lazy.nvim reports plugin config
--- errors this way; they never reach `v:errmsg`).
---@return string[]
function Child:notify_errors()
    return self:lua([[
        local errors = {}
        if _G.Snacks and Snacks.notifier then
            for _, item in ipairs(Snacks.notifier.get_history()) do
                if item.level == "error" then table.insert(errors, tostring(item.msg)) end
            end
        end
        return errors
    ]])
end

--- Run Lua in the child and return its result.
---@param code string Lua chunk; `...` holds the extra args
---@return any
function Child:lua(code, ...)
    local result = vim.rpcrequest(self.chan, "nvim_exec_lua", code, { ... })
    -- a nil result arrives over RPC as vim.NIL, which is truthy
    if result == vim.NIL then return nil end
    return result
end

--- Run Lua in the child repeatedly until it returns a truthy value.
---@param code string Lua chunk returning a truthy value when done
---@param timeout? integer milliseconds
---@return any
function Child:wait_for(code, timeout, ...)
    local args = { ... }
    local result
    local ok = vim.wait(timeout or self.timeout, function()
        result = self:lua(code, unpack(args))
        return result ~= nil and result ~= false
    end, 200)
    return ok and result or nil
end

--- Open a file in the child and wait for the FileType event to settle.
---@param path string
function Child:edit(path)
    self:lua("vim.cmd.edit(vim.fn.fnameescape(...))", path)
    -- let BufReadPre/FileType-triggered lazy loads and LSP startup run
    self:lua("vim.wait(100)")
end

function Child:stop() pcall(vim.fn.jobstop, self.chan) end

return M
