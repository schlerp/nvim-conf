std = "luajit"
globals = { "vim" }
read_globals = { "Snacks" }
-- stylua owns line wrapping (see .stylua.toml); long strings/comments are fine
max_line_length = false
exclude_files = { ".tests/" }

files["tests/"] = { std = "+busted" }
files["tests/helper.lua"] = { globals = { "TEST_ROOT" } }
files["tests/**/*_spec.lua"] = { read_globals = { "TEST_ROOT" } }
