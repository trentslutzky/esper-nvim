-- LSP setup for Nvim 0.11+.
--
-- Servers are configured with vim.lsp.config() and started with
-- vim.lsp.enable(); the old require("lspconfig").<server>.setup() API is gone.
-- nvim-lspconfig only supplies the default per-server configs (cmd, filetypes,
-- root markers), and mason-lspconfig enables every server installed via Mason.

-- advertise nvim-cmp's completion capabilities to every server
vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = {
        userThirdParty = { vim.fn.expand("~/.local/share/LuaAddons") },
        checkThirdParty = "Apply",
      },
      diagnostics = {
        globals = { "vim", "love" },
      },
    },
  },
})

vim.lsp.config("qmlls", {
  cmd = { "/usr/lib/qt6/bin/qmlls", "-I", "/usr/lib/qt6/qml", "-E" },
  handlers = {
    -- drop two noisy qmlls diagnostics
    ["textDocument/publishDiagnostics"] = function(err, result, ctx)
      if result and result.diagnostics then
        result.diagnostics = vim.tbl_filter(function(d)
          return not d.message:find("is not creatable", 1, true)
            and not d.message:find("Unqualified access", 1, true)
        end, result.diagnostics)
      end
      vim.lsp.handlers["textDocument/publishDiagnostics"](err, result, ctx)
    end,
  },
})

require("mason").setup()
-- automatic_enable (on by default) calls vim.lsp.enable() for every
-- Mason-installed server, so installing one in :Mason is all that's needed.
require("mason-lspconfig").setup()

-- Diagnostics: signs + underline in the buffer, message text via diagflow
-- in the top-right corner for the current line.
vim.diagnostic.config({
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "󰗖",
      [vim.diagnostic.severity.HINT] = "",
      [vim.diagnostic.severity.INFO] = "",
    },
  },
  underline = true,
  update_in_insert = false,
  severity_sort = false,
})

require("diagflow").setup({
  scope = "line",
  text_align = "right",
  placement = "top",
  show_sign = true,
  show_borders = true,
  max_height = 20,
})

-- Nvim 0.12 has a builtin `:lsp` command, so nvim-lspconfig no longer defines
-- :LspInfo and friends. Keep the old names as aliases.
vim.api.nvim_create_user_command("LspInfo", "checkhealth vim.lsp", { desc = "Show LSP status" })
vim.api.nvim_create_user_command("LspLog", function()
  vim.cmd.tabnew(vim.lsp.log.get_filename())
end, { desc = "Open the LSP log" })
