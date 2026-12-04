-- Saving a badly formatted file should format it on save.

local child = require("child")

local cases = {
    {
        name = "python with ruff",
        ext = "py",
        input = "x = {  'a':1 }\n",
        expected = 'x = {"a": 1}\n',
    },
    {
        name = "python imports are organised",
        ext = "py",
        input = "import sys\nimport os\n\nprint(os, sys)\n",
        expected = "import os\nimport sys\n\nprint(os, sys)\n",
    },
    {
        name = "typescript with prettier",
        ext = "ts",
        input = "const x = {a:1}\n",
        expected = "const x = { a: 1 };\n",
    },
    {
        -- the bash lang def covers the "sh" filetype; shfmt never ran before
        name = "shell with shfmt",
        ext = "sh",
        input = "if true; then\necho hi\nfi\n",
        -- conform passes 'shiftwidth'/'expandtab' (4 spaces) to shfmt
        expected = "if true; then\n    echo hi\nfi\n",
    },
    {
        name = "trailing whitespace is trimmed",
        ext = "lua",
        input = "local x = 1   \nreturn x\n",
        expected = "local x = 1\nreturn x\n",
    },
    {
        name = "lua with stylua",
        ext = "lua",
        input = "local x = {  1,2 }\nreturn x\n",
        expected = "local x = { 1, 2 }\nreturn x\n",
    },
}

describe("format on save", function()
    local nvim

    before_each(function() nvim = child.start() end)
    after_each(function() nvim:stop() end)

    for _, case in ipairs(cases) do
        it(case.name, function()
            local path = vim.fn.tempname() .. "." .. case.ext
            vim.fn.writefile(vim.split(case.input, "\n", { trimempty = true }), path)

            nvim:edit(path)
            -- wait for the LSP client before saving so format-on-save is wired up
            nvim:wait_for("return #vim.lsp.get_clients({ bufnr = 0 }) > 0", 30000)
            nvim:lua("vim.cmd.write()")

            local expected = case.expected
            local content = nvim:wait_for(
                [[
                local text = table.concat(vim.fn.readfile(...), "\n") .. "\n"
                return text == select(2, ...) and text
                ]],
                15000,
                path,
                expected
            )
            assert.are.equal(
                expected,
                content or table.concat(vim.fn.readfile(path), "\n") .. "\n"
            )
            vim.fn.delete(path)
        end)
    end
end)
