return {
  "stevearc/conform.nvim",
  init = function()
    require("config.lsp.format").setup_command()
  end,
  opts = {
    default_format_opts = {
      timeout_ms = 3000,
      async = false, -- not recommended to change
      quiet = false, -- not recommended to change
      lsp_format = "fallback", -- not recommended to change
    },
    format_on_save = require("config.lsp.format").format_on_save,
    formatters_by_ft = {
      lua = { "stylua" },
      sh = { "shfmt", "shellcheck" },
      bash = { "shfmt", "shellcheck" },
      python = { "ruff_organize_imports", "ruff_format", "ruff_fix" },
      go = { "goimports", "gofmt" },
      sql = { "sqlfluff" },
      cmake = { "cmake_format" },
      javascript = { "prettierd", "prettier", stop_after_first = true },
      javascriptreact = { "prettierd", "prettier", stop_after_first = true },
      typescript = { "prettierd", "prettier", stop_after_first = true },
      typescriptreact = { "prettierd", "prettier", stop_after_first = true },
      css = { "prettierd", "prettier", stop_after_first = true },
      html = { "prettierd", "prettier", stop_after_first = true },
      json = { "prettierd", "prettier", stop_after_first = true },
      jsonc = { "prettierd", "prettier", stop_after_first = true },
      markdown = { "prettierd", "prettier", stop_after_first = true },
      yaml = { "prettierd", "prettier", stop_after_first = true },
    },
    -- The options you set here will be merged with the builtin formatters.
    -- You can also define any custom formatters here.
    formatters = {
      -- # Example of using dprint only when a dprint.json file is present
      -- dprint = {
      --   condition = function(ctx)
      --     return vim.fs.find({ "dprint.json" }, { path = ctx.filename, upward = true })[1]
      --   end,
      -- },
      --
      -- # Example of using shfmt with extra args
      -- shfmt = {
      --   prepend_args = { "-i", "2", "-ci" },
      -- },
      sqlfluff = {
        require_cwd = true,
        cwd = function(self, ctx)
          return require("config.sqlfluff").cwd(ctx.filename)
        end,
        -- Pass stdin with the real filename so SQLFluff can discover per-project config.
        args = require("config.sqlfluff").format_args,
      },
      cmake_format = {
        prepend_args = { "--tab-size", "4" },
      },
    },
  },
  dependencies = {
    {
      "mason-org/mason.nvim",
      opts = {
        ensure_installed = {
          "stylua",
          "shfmt",
          "shellcheck",
          "goimports",
          "sqlfluff",
          "cmakelang",
          "prettierd",
        },
      },
    },
  },
}
