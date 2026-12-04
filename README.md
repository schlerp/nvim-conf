# Nvim Config

![screenshot of neovim config](.assets/dashboard.png)

This is my neovim config.
This config suits me, feel free to fork and customise this repository.
The main "gimmick" of this config setup is the "lang" files found in `nvim/lua/core/langs`.
These "lang" files define the LSP servers, linters and formatters for each language.

## Prerequisites

* Neovim **0.12** or newer (nvim-treesitter's `main` branch needs it, and the LSP setup uses `vim.lsp.config`/`vim.lsp.enable`).
* The [`tree-sitter` CLI](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md) 0.26+ and a C compiler, to build parsers (e.g. `brew install tree-sitter-cli`; not from npm).
* `git`, `curl`, `tar`, and the toolchains Mason uses to install tools (`node`, `python`/`uv`, `go`, `cargo`).
* A [nerd patched font](https://github.com/ryanoasis/nerd-fonts).

## Usage

You can use the built in `install.sh` script to do a fresh install of this config into `~/.config/nvim`.
It backs up an existing `~/.config/nvim` first.
It is also suggested to remove the existing nvim local data where plugins are installed `rm -rf ~/.local/share/nvim`.

```bash
# clean up existing neovim plugin/cache files
rm -rf ~/.local/share/nvim

# copy the config (latest release; see ./install.sh -h for options)
./install.sh

# start neovim
nvim
```

When you start neovim you should see the `Lazy` package manager install all of the plugins (at the versions in `nvim/lazy-lock.json`).
Run `:MasonToolsInstall` to install the LSP servers, linters and formatters the enabled languages need.
Treesitter installs the parsers for the enabled languages in the background.

## Language definitions

Each file in `nvim/lua/core/langs/` returns a `LanguageDefinition` (see `nvim/lua/types.lua`):

| Field | Description |
| --- | --- |
| `lang_name` | Name of the language, e.g. `"python"` |
| `filetypes` | Optional. Vim filetypes it covers; defaults to `{ lang_name }` (e.g. bash covers `sh`) |
| `formatters` | [conform.nvim](https://github.com/stevearc/conform.nvim) formatter names, run on save in order |
| `linters` | [nvim-lint](https://github.com/mfussenegger/nvim-lint) linter names, run on save and on leaving insert mode |
| `lsp_servers` | `{ lsp_name, lsp_settings }` pairs; `lsp_settings` is passed to `vim.lsp.config()` (server settings go under `settings`) |
| `extra_mason` | Optional. Extra Mason packages to install |
| `treesitter_lang` | Optional. Treesitter parser to use when it differs from `lang_name` |

To add a language:

1. Add a language definition file to `nvim/lua/core/langs/`.
2. Add its name to `enabled_langs` in `nvim/lua/config/langs.lua` (without that file, every built-in language is enabled).
3. Or, for a one-off, add the definition to `custom_lang_defs` in `nvim/lua/config/langs.lua`.

Tools are installed with Mason; lspconfig server names (e.g. `lua_ls`) and conform names (e.g. `ruff_format`) are mapped to Mason packages for you.

![Lua Language Config](.assets/lang_config_lua.png)

### Python

[ty](https://docs.astral.sh/ty/) is the type checker and language server (hover, completion, go-to-definition, references), type checking every file in the project.
[ruff](https://docs.astral.sh/ruff/) lints, organises imports and formats on save.

## Optional features

`nvim/lua/config/features.lua` turns optional plugins on or off. A plugin that is off is not installed.

| Feature | Plugins |
| --- | --- |
| `use_copilot` | copilot.lua, sidekick.nvim |
| `use_scrollbars` | nvim-scrollbar |
| `use_start_page` | alpha-nvim |
| `use_kraken` | kraken.nvim (private), on when the `USE_KRAKEN` environment variable is truthy |

## Development

`make test` runs the same checks as CI: stylua, luacheck, a lua-language-server type check, unit tests and integration tests.
The integration tests start Neovim with this config from an isolated `.tests/` directory, so they never touch your real config.
They need [busted](https://lunarmodules.github.io/busted/) and [nlua](https://github.com/mfussenegger/nlua):

```bash
brew install stylua luacheck lua-language-server tree-sitter-cli
luarocks --local --lua-version=5.1 install busted
luarocks --local --lua-version=5.1 install nlua

make test             # everything
make test-unit        # fast, no plugins
make test-integration # installs plugins, Mason tools and parsers into .tests/ first
```

A weekly workflow updates the plugins and opens a pull request with the new lockfile if the tests pass.

### Releases

Commit subjects follow [conventional commits](https://www.conventionalcommits.org/) (`feat:`, `fix:`, `chore:`, ...), which CI checks.
Pushing a `v*` tag creates a GitHub release whose notes list every commit since the previous tag, grouped by type (see `cliff.toml`).
Merge pull requests with "Rebase and merge" so each commit appears in the notes.
See [RELEASE.md](RELEASE.md) for how to cut a release.

## Authors

* Patty C. ([schlerp](https://github.com/schlerp))
