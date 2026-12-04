local M = {}

--- Run git in the current directory and return its trimmed stdout
---@param args string[]
---@return string output empty string when git fails
local function git(args)
    local cmd = vim.list_extend({ "git" }, args)
    local ok, result = pcall(
        function() return vim.system(cmd, { text = true }):wait() end
    )
    if not ok or result.code ~= 0 then return "" end
    return vim.trim(result.stdout or "")
end

--- Get the current git branch name
---@return string branch empty string when not in a repo
local function get_current_git_branch()
    return git({ "rev-parse", "--abbrev-ref", "HEAD" })
end

--- Get the default branch of the `origin` remote
---@return string branch empty string when it cannot be found
local function get_default_git_branch()
    -- e.g. "origin/main" or "origin/release/2.0"
    local ref = git({ "rev-parse", "--abbrev-ref", "origin/HEAD" })
    return (ref:gsub("^origin/", ""))
end

--- Build the snacks.gitbrowse config for the current file
---@param in_current_branch? boolean link to the current branch (default) or the default branch
---@param is_visual? boolean link to the visually selected lines
---@return snacks.gitbrowse.Config
function M.build_gitbrowse_config(in_current_branch, is_visual)
    if in_current_branch == nil then in_current_branch = true end
    if is_visual == nil then is_visual = false end

    local start_line, end_line
    if is_visual then
        start_line = vim.fn.line("v")
        end_line = vim.fn.line(".")
        if start_line > end_line then
            start_line, end_line = end_line, start_line
        end
    end

    return {
        notify = true,
        what = "file",
        branch = in_current_branch and get_current_git_branch()
            or get_default_git_branch(),
        line_start = start_line,
        line_end = end_line,
    }
end

return M
