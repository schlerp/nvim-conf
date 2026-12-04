# Run the same checks locally as CI does.
#
# Everything Neovim writes (plugins, Mason packages, parsers, logs) goes into
# .tests/, and the repo's nvim/ dir is symlinked in as the config, so running
# these targets never touches your real ~/.config/nvim or ~/.local/share/nvim.

TEST_HOME := $(CURDIR)/.tests
export XDG_CONFIG_HOME := $(TEST_HOME)/config
export XDG_DATA_HOME := $(TEST_HOME)/data
export XDG_STATE_HOME := $(TEST_HOME)/state
export XDG_CACHE_HOME := $(TEST_HOME)/cache
export PATH := $(HOME)/.luarocks/bin:$(PATH)
# kraken.nvim is a private repo; keep it out of tests and CI
export USE_KRAKEN := 0
# fail plugin clones instead of hanging on a credentials prompt
export GIT_TERMINAL_PROMPT := 0
# busted/nlua are installed with `luarocks --local --lua-version=5.1`
export LUA_PATH := $(shell luarocks --lua-version=5.1 --local path --lr-path 2>/dev/null);;
export LUA_CPATH := $(shell luarocks --lua-version=5.1 --local path --lr-cpath 2>/dev/null);;

LUAROCKS_BIN ?= $(HOME)/.luarocks/bin
BUSTED := $(LUAROCKS_BIN)/busted --lua=$(LUAROCKS_BIN)/nlua
LUA_DIRS := nvim tests

.PHONY: test lint fmt fmt-check typecheck test-unit test-integration plugins update-plugins deps clean

test: fmt-check lint typecheck test-unit test-integration

fmt:
	stylua $(LUA_DIRS)

fmt-check:
	stylua --check $(LUA_DIRS)

lint:
	luacheck $(LUA_DIRS)

# needs plugin sources for their type annotations, but not the Mason tools
typecheck: plugins
	VIMRUNTIME="$$(nvim --clean --headless -c 'lua io.write(vim.env.VIMRUNTIME)' +qa)" \
		lua-language-server --check=nvim --checklevel=Warning \
		--configpath=$(CURDIR)/.luarc.json --logpath=$(TEST_HOME)/luals \
		| tee $(TEST_HOME)/typecheck.log
	@grep -q "no problems found" $(TEST_HOME)/typecheck.log

test-unit:
	$(BUSTED) --run=unit < /dev/null

$(XDG_CONFIG_HOME)/nvim:
	mkdir -p $(XDG_CONFIG_HOME)
	ln -sfn $(CURDIR)/nvim $(XDG_CONFIG_HOME)/nvim

# install plugins only, pinned by nvim/lazy-lock.json
plugins: $(XDG_CONFIG_HOME)/nvim
	nvim --headless -l tests/bootstrap.lua plugins

# update every plugin and rewrite nvim/lazy-lock.json
update-plugins: $(XDG_CONFIG_HOME)/nvim
	nvim --headless -l tests/bootstrap.lua update

# plugins, plus Mason tools and treesitter parsers
deps: $(XDG_CONFIG_HOME)/nvim
	nvim --headless -l tests/bootstrap.lua all

test-integration: deps
	$(BUSTED) --run=integration < /dev/null

clean:
	rm -rf $(TEST_HOME)
