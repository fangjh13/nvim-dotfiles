# Neovim Dotfiles

My personal Neovim configuration.

| module          | name                                                                     |
| --------------- | ------------------------------------------------------------------------ |
| Plugin Manager  | [lazy.nvim](https://github.com/folke/lazy.nvim)                          |
| LSP             | [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)               |
| Package Manager | [mason](https://github.com/mason-org/mason.nvim)                         |
| Formatter       | [conform.nvim](https://github.com/stevearc/conform.nvim)                 |
| Linter          | [nvim-lint](https://github.com/mfussenegger/nvim-lint)                   |
| AI Assistant    | [copilot](https://www.npmjs.com/package/@github/copilot-language-server) |
| Debugger        | [vimspector](https://github.com/puremourning/vimspector)                 |

## Usage

Linux/macOS soft link to home config folder `~/.config/nvim`.

```shell
ln -sf $PWD ~/.config/nvim
```

The first launch will be a bit slow; neovim will automatically install the relevant plugins and dependencies.

## Support Programming Languages

The following programming languages that I use are mainly supported and can be added as needed.

### Lua

- [lua_ls](https://github.com/luals/lua-language-server)
- [lazydev.nvim](https://github.com/folke/lazydev.nvim)

### Go

- [gopls](https://github.com/golang/tools/tree/master/gopls)

### Python

- [pyright](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#pyright)
- [ruff](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#ruff)
- [venv-selector](https://github.com/linux-cultist/venv-selector.nvim) virtual environment selector

For setup, default behavior, and project-specific settings, see [Python Project Setup](./docs/python.md).

### Nix

- [nixd](https://github.com/nix-community/nixd)

NOTE: nixd need manual install

### Rust

- [rust_analyzer](https://github.com/rust-lang/rust-analyzer)

### C/C++

- [clangd](https://clangd.llvm.org/installation.html)
- [neocmake](https://github.com/neocmakelsp/neocmakelsp)

NOTE: clangd need manual install in aarch64 platform, mason not support it yet.

For details, see [C/C++ LSP Setup](./docs/cpp.md)

### Bash

- [bashls](https://github.com/bash-lsp/bash-language-server)
- [shellcheck](https://github.com/koalaman/shellcheck)

### SQL

- [Tree-sitter SQL](https://github.com/tree-sitter-grammars/tree-sitter-sql) syntax highlighting
- [SQLFluff](https://docs.sqlfluff.com/) formatter and linter

SQL files do not use a SQL LSP in this config. SQLFluff is installed by Mason and is used through:

- `conform.nvim` for format-on-save
- `nvim-lint` for diagnostics on `BufWritePost`, `BufReadPost`, and `InsertLeave`

Open a `*.sql` file and save it with `:w` to format it automatically. Use `:LspFormatToggle` to toggle format-on-save.

SQLFluff lint diagnostics appear in the normal Neovim diagnostic UI. If they are too noisy, use `:SqlfluffLintToggle` to disable.

Standalone SQL files fall back to the `ansi` dialect configured in `lua/config/sqlfluff.lua`. For real projects, add a SQLFluff config file near your SQL files so the correct dialect and rules are used. Example `.sqlfluff`:

```ini
[sqlfluff]
dialect = postgres

[sqlfluff:indentation]
tab_space_size = 2

[sqlfluff:rules:capitalisation.keywords]
capitalisation_policy = lower
```

Equivalent `pyproject.toml` example:

```toml
[tool.sqlfluff.core]
dialect = "postgres"

[tool.sqlfluff.indentation]
tab_space_size = 2

[tool.sqlfluff.rules.capitalisation.keywords]
capitalisation_policy = "lower"
```

### HTML

- [superhtml](https://github.com/kristoff-it/superhtml) HTML5 validator, formatter, and LSP
- [prettierd](https://github.com/fsouza/prettierd) / [prettier](https://prettier.io/) formatter

### TypeScript / JavaScript

- [ts_ls](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#ts_ls) TypeScript Language Server (LSP, completions, inlay hints)
- [eslint](https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#eslint) linter with auto-fix on save
- [prettierd](https://github.com/fsouza/prettierd) / [prettier](https://prettier.io/) formatter
