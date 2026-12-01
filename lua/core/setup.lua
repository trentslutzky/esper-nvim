require('core.plugin_configs')

local colors = require("colors")

vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    local current_buf = vim.api.nvim_get_current_buf()
    -- Check if the previous buffer was [No Name]
    if vim.bo[current_buf].buflisted and vim.api.nvim_buf_get_name(current_buf) ~= "" then
      -- Iterate over all buffers to find [No Name]
      for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.bo[buf].buflisted and vim.api.nvim_buf_get_name(buf) == "" then
          vim.api.nvim_buf_delete(buf, { force = true }) -- Delete the [No Name] buffer
        end
      end
    end
  end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
	group = vim.api.nvim_create_augroup("edit_text", { clear = true }),
	pattern = { "gitcommit", "markdown", "txt", "text" },
	desc = "Enable spell checking and text wrapping for certain filetypes",
	callback = function()
		vim.opt_local.wrap = true
		vim.opt_local.spell = true
	end,
})

-- Function to get the function name under the cursor
local function get_function_name()
  local current_node = vim.treesitter.get_node()
  local expr = current_node
  while expr do
    if expr:type() == 'function_definition' or expr:type() == 'class_definition' then
        break
    end
    expr = expr:parent()
  end

  if not expr then return "" end

  return (vim.treesitter.get_node_text(expr:child(1), 0))
end

-- function to open Neotree if launched with no arguments
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    if vim.fn.argv(0) == '' then
      vim.cmd(':Neotree current')
    end
  end,
})


vim.api.nvim_create_user_command("RunTestAtCursor", 
  function(opts)
    local function_name = get_function_name()
    if function_name == "" then
      print("No function name found!")
      return
    end
    line = 'pytest --reuse-db --disable-warnings --no-header --show-capture=all -q -k ' .. function_name
    vim.cmd(':FloatermNew --disposable --cwd=~/narmi/banking --position=bottom --width=1.0 --height=0.5 ' .. line)
  end,
  { nargs = 0 }
)

require("yanky").setup({
  highlight = {
    on_put = true,
    on_yank = true,
    timer = 100,
  },
})

require('numbers').setup({
  excluded_filetypes = {
      "help",
      "dashboard",
      "octo",
      "NvimTree",
      "bufferpane",
      "SidebarNvim",
      "startup",
      "Atlas",
      "TelescopePrompt",
      "NeogitStatus",
      "NeogitPopup",
      "neo-tree",
      "neo-tree-popup",
      "floaterm",
  },
})

-- nvim-treesitter (main branch): the old master `highlight`/`auto_install`
-- module system is gone. Parsers are installed via the `nvim-treesitter`
-- module (requires the `tree-sitter` CLI to compile), and highlighting is
-- enabled per-buffer with vim.treesitter.start() from a FileType autocmd.
local ts = require("nvim-treesitter")

-- Install any parsers we care about that aren't present yet. Guarded on the
-- tree-sitter CLI so startup stays error-free if it isn't installed; existing
-- parsers on runtimepath keep highlighting either way.
if vim.fn.executable("tree-sitter") == 1 then
  -- lua/vim/python are the languages this config actually uses; vimdoc,
  -- markdown, markdown_inline and query are the filetypes whose built-in
  -- ftplugins auto-start treesitter, so they need matching parsers present.
  local want = {
    "lua", "vim", "vimdoc", "python",
    "markdown", "markdown_inline", "query",
  }
  local have = {}
  for _, lang in ipairs(ts.get_installed()) do
    have[lang] = true
  end
  local missing = vim.tbl_filter(function(lang)
    return not have[lang]
  end, want)
  if #missing > 0 then
    ts.install(missing)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ts_highlight", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if lang then
      pcall(vim.treesitter.start, ev.buf, lang)
    end
  end,
})

require("ibl").setup {
  scope = { enabled = false, show_start = false }
}

require('hlslens').setup({
  auto_enable = false,
  calm_down = true,
  nearest_only = true,
  nearest_float_when = 'never'
})

-- require("scrollbar.handlers.search").setup()
-- require("scrollbar").setup({
--   marks = {
--     Search = { color = term(2) },
--      Error = { color = term(1) },
--       Warn = { color = term(3) },
--       Info = { color = term(4) },
--       Hint = { color = term(4) },
--       Misc = { color = term(15) },
--   },
--   excluded_filetypes = {
--     "cmp_docs",
--     "cmp_menu",
--     "noice",
--     "TelescopePrompt",
--     "Atlas",
--     "NvimTree",
--     "neo-tree",
--     "neo-tree-popup",
--     "floaterm",
--   }
-- })
--
require'nvim-lastplace'.setup{}

require('todo-comments').setup()

require('nvim_comment').setup()

require('gitsigns').setup({
  signs = {
    add          = { text = '▕' },
    change       = { text = '▕' },
    delete       = { text = '╺' },
    topdelete    = { text = '‾' },
    changedelete = { text = '~' },
    untracked    = { text = '┆' },
  },
})

-- require('autoclose').setup({
--   disable_filetype = { "TelescopePrompt" , "vim" },
-- })

-- g.floaterm_title = ""
-- g.floaterm_borderchars = "        "
-- g.floaterm_autoclose = 0

-- require('neorg').setup {
--     load = {
--         ["core.defaults"] = {},
--         ["core.dirman"] = {
--             config = {
--                 workspaces = {
--                     narmi = "~/notes/narmi",
--                     finances = "~/notes/finances",
--                 }
--             }
--         }
--     }
-- }

require('gitblame').setup {
  enabled = true,
  display_virtual_text = false,
}

-- require("startup").setup({ theme = "startify" })

local my_reactive_preset = {
  name = 'custom',
  modes = {
    no = {
      winhl = {},
      hl = {},
      operators = {
        d = {
          winhl = {
            CursorLineNr = { fg = colors.accent_red, bg = colors.bg_1 }
          },
        },
        y = {
          winhl = {
            CursorLineNr = { fg = colors.accent_yellow, bg = colors.bg_1 }
          },
        },
        [">"] = { winhl = { CursorLineNr = { fg = colors.accent_blue, bg = colors.bg_1 }}},
        ["<"] = { winhl = { CursorLineNr = { fg = colors.accent_blue, bg = colors.bg_1 }}},
      }
    },
    i = {
      winhl = {
        CursorLineNr = { fg = colors.accent_green, bg = colors.bg_1 },
      },
    },
    [{ 'v', 'V', '\x16' }] = {
      winhl = {
        CursorLineNr = { fg = colors.accent_yellow, bg = colors.bg_3 }
      },
    }
  }
}

require("reactive").add_preset(my_reactive_preset)

require("reactive").setup({
  custom = true,
})

-- require("atlas").setup({
--   open = false,
-- })

-- require('neogit').setup({
--   kind = "vsplit",
-- })


-- require("leap").set_default_mappings()
