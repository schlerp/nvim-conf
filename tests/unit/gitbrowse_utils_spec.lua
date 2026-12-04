local gitbrowse_utils = require("core.utils.gitbrowse_utils")

local function git(dir, ...)
    local result = vim.system({
        "git",
        "-C",
        dir,
        "-c",
        "user.name=t",
        "-c",
        "user.email=t@t",
        -- a global commit.gpgsign would block on a pinentry prompt
        "-c",
        "commit.gpgsign=false",
        ...,
    }, { text = true }):wait()
    assert(result.code == 0, result.stderr)
    return vim.trim(result.stdout)
end

-- a repo cloned from an "origin" whose default branch is `default_branch`,
-- with `branch` checked out; runs `fn` with the clone as cwd
local function in_temp_clone(default_branch, branch, fn)
    local root = vim.fn.tempname()
    local origin, clone = root .. "/origin", root .. "/clone"
    vim.fn.mkdir(origin, "p")
    git(origin, "init", "-q", "-b", default_branch)
    git(origin, "commit", "-q", "--allow-empty", "-m", "init")
    vim.system({ "git", "clone", "-q", origin, clone }):wait()
    if branch ~= default_branch then git(clone, "switch", "-q", "-c", branch) end

    local old = vim.fn.getcwd()
    vim.cmd.cd(clone)
    local ok, err = pcall(fn)
    vim.cmd.cd(old)
    vim.fn.delete(root, "rf")
    assert(ok, err)
end

describe("gitbrowse_utils.build_gitbrowse_config", function()
    it("uses the current branch", function()
        in_temp_clone("main", "feature/x", function()
            local config = gitbrowse_utils.build_gitbrowse_config(true, false)
            assert.are.equal("feature/x", config.branch)
            assert.are.equal("file", config.what)
            assert.is_nil(config.line_start)
        end)
    end)

    it("uses the remote default branch, including names with a slash", function()
        in_temp_clone("release/2.0", "feature/x", function()
            local config = gitbrowse_utils.build_gitbrowse_config(false, false)
            assert.are.equal("release/2.0", config.branch)
        end)
    end)

    it("defaults to the current branch and no line range", function()
        in_temp_clone("main", "topic", function()
            local config = gitbrowse_utils.build_gitbrowse_config()
            assert.are.equal("topic", config.branch)
            assert.is_nil(config.line_start)
            assert.is_nil(config.line_end)
        end)
    end)

    it("returns an empty branch outside a git repo", function()
        local dir = vim.fn.tempname()
        vim.fn.mkdir(dir, "p")
        local old = vim.fn.getcwd()
        vim.cmd.cd(dir)
        local ok, config = pcall(gitbrowse_utils.build_gitbrowse_config, false, false)
        vim.cmd.cd(old)
        vim.fn.delete(dir, "rf")
        assert.is_true(ok)
        assert.are.equal("", config.branch)
    end)
end)
