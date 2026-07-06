local M = {}

M.augroup = vim.api.nvim_create_augroup("LspFormat", { clear = true })

M.autoformat = true

local utils = require "utils"
local conform

local function get_conform()
  if conform then
    return conform
  end

  local ok, mod = pcall(require, "conform")
  if ok then
    conform = mod
    return conform
  end

  return nil
end

function M.setup_command()
  if vim.fn.exists ":LspFormatToggle" == 2 then
    return
  end

  vim.api.nvim_create_user_command("LspFormatToggle", function()
    M.toggle()
  end, {
    desc = "Toggle format on save",
  })
end

-- toggle auto format on save file
function M.toggle()
  M.autoformat = not M.autoformat
  if M.autoformat then
    utils.info("Enabled format on save", "Formatting")
  else
    utils.warn("Disabled format on save", "Formatting")
  end
end

function M.format_opts(bufnr, timeout)
  return {
    timeout_ms = timeout or 3000,
    bufnr = bufnr or vim.api.nvim_get_current_buf(),
    async = false,
    quiet = false,
    lsp_format = "fallback",
  }
end

function M.format_on_save(bufnr)
  if not M.autoformat then
    return nil
  end

  return M.format_opts(bufnr)
end

function M.setup(client, bufnr)
  M.setup_command()

  -- Conform owns format-on-save when available, including buffers without LSP.
  if get_conform() then
    return
  end

  if not client.server_capabilities.documentFormattingProvider then
    return
  end

  if not M.autoformat then
    return
  end

  -- set up auto format on save
  vim.api.nvim_clear_autocmds {
    group = M.augroup,
    buffer = bufnr,
  }
  vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function()
      if M.autoformat then
        M.buf_format(bufnr)
      end
    end,
    buffer = bufnr,
    group = M.augroup,
  })
end

function M.buf_format(bufnr, timeout)
  if timeout == "" or timeout == nil then
    timeout = 3000
  end
  local conform_client = get_conform()
  if conform_client then
    conform_client.format(M.format_opts(bufnr, timeout))
    return
  end
  -- lsp format
  vim.lsp.buf.format {
    timeout_ms = timeout,
    bufnr = bufnr or vim.api.nvim_get_current_buf(),
  }
end

return M
