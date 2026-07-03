local M = {}
local utils = require "utils"

-- SQLFluff usage in this config:
-- * Mason installs the `sqlfluff` executable via `lua/config/conform.lua`.
-- * SQL buffers format on save through conform.nvim and lint through nvim-lint.
-- * Toggle SQLFluff diagnostics with `:SqlfluffLintToggle`; formatting stays enabled.
-- * Add `.sqlfluff`, `[tool.sqlfluff]` in `pyproject.toml`, or `[sqlfluff]`
--   in `setup.cfg`/`tox.ini` near your SQL files to set dialect and rules.
-- * Without a project SQLFluff config, standalone SQL uses `M.default_dialect`.
local config_files = { ".sqlfluff", "pyproject.toml", "setup.cfg", "tox.ini" }

M.default_dialect = "ansi"

function M.lint_enabled()
  return vim.g.sqlfluff_lint_enabled ~= false
end

function M.setup_lint_toggle(lint, lint_callback)
  vim.g.sqlfluff_lint_enabled = M.lint_enabled()

  vim.api.nvim_create_user_command("SqlfluffLintToggle", function()
    vim.g.sqlfluff_lint_enabled = not M.lint_enabled()

    if M.lint_enabled() then
      utils.info("Enabled SQLFluff diagnostics", "SQLFluff")
      if vim.bo.filetype == "sql" and lint_callback then
        lint_callback()
      end
      return
    end

    local namespace = lint.get_namespace "sqlfluff"
    vim.diagnostic.reset(namespace)
    utils.warn("Disabled SQLFluff diagnostics", "SQLFluff")
  end, {
    desc = "Toggle SQLFluff diagnostics",
  })
end

-- I am not using LSP for SQL files, so Conform registers SQL format-on-save directly.
-- Toggle it with `:LspFormatToggle`; other filetypes keep the LSP attach formatting path.
function M.format_on_save(bufnr)
  if vim.bo[bufnr].filetype ~= "sql" then
    return nil
  end

  if not require("config.lsp.format").autoformat then
    return nil
  end

  return {
    bufnr = bufnr,
    timeout_ms = 3000,
    async = false,
    quiet = false,
    lsp_format = "fallback",
  }
end

local function start_path(filename)
  if filename and filename ~= "" then
    return vim.fs.dirname(filename)
  end
  return vim.fn.getcwd()
end

local function has_sqlfluff_config(path)
  local name = vim.fs.basename(path)
  if name == ".sqlfluff" then
    return true
  end

  local ok, lines = pcall(vim.fn.readfile, path, "", 200)
  if not ok then
    return false
  end

  for _, line in ipairs(lines) do
    if name == "pyproject.toml" and line:match "^%s*%[tool%.sqlfluff[%].]" then
      return true
    end
    if (name == "setup.cfg" or name == "tox.ini") and line:match "^%s*%[sqlfluff[%]:]" then
      return true
    end
  end

  return false
end

function M.stdin_filename(filename)
  filename = filename or vim.api.nvim_buf_get_name(0)
  if filename ~= "" then
    return filename
  end
  return vim.fn.expand "%:p"
end

function M.config_file(filename)
  local candidates = vim.fs.find(config_files, {
    path = start_path(filename),
    upward = true,
    limit = 20,
  })

  for _, candidate in ipairs(candidates) do
    if has_sqlfluff_config(candidate) then
      return candidate
    end
  end

  return nil
end

function M.cwd(filename)
  local config_file = M.config_file(filename)
  if config_file then
    return vim.fs.dirname(config_file)
  end

  local marker = vim.fs.find({ ".git" }, {
    path = start_path(filename),
    upward = true,
    limit = 1,
  })[1]

  if marker then
    return vim.fs.dirname(marker)
  end

  return start_path(filename)
end

function M.default_dialect_arg(filename)
  if M.config_file(filename) then
    return nil
  end
  return "--dialect=" .. M.default_dialect
end

function M.format_args(_, ctx)
  local filename = M.stdin_filename(ctx.filename)
  local args = {
    "format",
    "--nocolor",
    "--stdin-filename",
    filename,
  }

  local dialect = M.default_dialect_arg(filename)
  if dialect then
    table.insert(args, dialect)
  end

  table.insert(args, "-")
  return args
end

return M
