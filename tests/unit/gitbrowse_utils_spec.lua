local gitbrowse_utils = require("core.utils.gitbrowse_utils")

-- run `fn` with the cwd set to a fresh git repo on `branch`
local function in_temp_repo(branch, fn)
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    local function git(...)
        local result = vim.system({ "git", "-C", dir, ... }, { text = true }):wait()
        assert(result.code == 0, result.stderr)
    end
    git("init", "-q", "-b", branch)
    git(
        "-c",
        "user.name=t",
        "-c",
        "user.email=t@t",
        "-c",
        -- a global commit.gpgsign would block on a pinentry prompt
        "commit.gpgsign=false",
        "commit",
        "-q",
        "--allow-empty",
        "-m",
        "init"
    )
    local old = vim.fn.getcwd()
    vim.cmd.cd(dir)
    local ok, err = pcall(fn)
    vim.cmd.cd(old)
    vim.fn.delete(dir, "rf")
    assert(ok, err)
end

describe("gitbrowse_utils", function()
    it("uses the current branch by default", function()
        in_temp_repo("feature-x", function()
            local config = gitbrowse_utils.build_gitbrows_config(true, false)
            assert.are.equal("feature-x", config.branch)
            assert.are.equal("file", config.what)
            assert.is_nil(config.line_start)
        end)
    end)
end)
