-- Formatting via conform.nvim, bound to <leader>F in keymap.lua.
--
-- Standalone formatters installed through Mason are listed per filetype here
-- (Mason's bin dir is on PATH, so conform finds them). Any filetype not listed
-- falls back to the attached language server's formatter, which covers
-- rust_analyzer, zls, lua_ls, taplo, ts_ls, cssls, etc.
require("conform").setup({
  formatters_by_ft = {
    c = { "clang-format" },
    cpp = { "clang-format" },
    gdscript = { "gdformat" },
  },
  default_format_opts = {
    lsp_format = "fallback",
  },
})
