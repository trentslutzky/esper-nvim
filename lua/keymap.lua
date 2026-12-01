
local set = vim.keymap.set

-- set leader to space (" ")
vim.g.mapleader = " "

-- clear search highlight
set("n","<leader>n",":nohlsearch<cr>")

-- Telescope bindings
set("n","<leader>d","<cmd>Telescope lsp_definitions<cr>")
set("n","<leader>r","<cmd>Telescope lsp_references<cr>")
set("n","<leader>of","<cmd>Telescope oldfiles<cr>")
set("n","<leader>f","<cmd>lua require('core.plugin_configs.telescope').project_files()<cr>")
set({"n","v"},"<leader>F",function() require("conform").format({ async = true }) end)
set("n","<leader>gc","<cmd>Telescope git_commits<cr>")
set("n","<leader>gs","<cmd>Telescope git_status theme=dropdown<cr>")
set("n","<leader>gS","<cmd>Telescope grep_string<cr>")
set("v","<leader>gS","<cmd>Telescope grep_string<cr>")
set("n","<leader>lg","<cmd>lua require('telescope.builtin').live_grep({ file_ignore_patterns = {'tests'} })<cr>")
set("n","<leader>lG","<cmd>Telescope live_grep<cr>")
--set("n","<leader>b","<cmd>Telescope buffers theme=ivy previewer=false <cr>")
set("n","<leader>b","<cmd>Neotree float buffers <cr>")
--set("n","<leader>s","<cmd>Neotree float document_symbols <cr>")
set("n","<leader>k","<cmd>Telescope keymaps<cr>")
set("n","<leader>t","<cmd>Telescope resume<cr>")
set("n","<leader>h","<cmd>Telescope highlights<cr>")
set("n","<leader>c","<cmd>Telescope command_palette theme=ivy<cr>")
set("n","<leader>p","<cmd>Gitsigns preview_hunk_inline<cr>")

-- nav directions to NEUO
set("n","<C-N>","<C-W>h")
set("n","<C-E>","<C-W>j")
set("n","<C-U>","<C-W>k")
set("n","<C-O>","<C-W>l")

-- also arrow keys for when using laptop keyboard
set("n","<C-Left>","<C-W>h")
set("n","<C-Down>","<C-W>j")
set("n","<C-Up>","<C-W>k")
set("n","<C-Right>","<C-W>l")

-- switch buffers with control-t
-- From neo-tree, leave the tree open and jump to the first open buffer in the
-- editing window instead of cycling buffers inside the tree's window.
set("n","<C-T>",function()
  if vim.bo.filetype ~= "neo-tree" then
    vim.cmd("bnext")
    return
  end
  local first = vim.tbl_filter(function(b)
    return vim.bo[b].buflisted
  end, vim.api.nvim_list_bufs())[1]
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype ~= "neo-tree" and vim.api.nvim_win_get_config(win).relative == "" then
      vim.api.nvim_set_current_win(win)
      if first then
        vim.api.nvim_set_current_buf(first)
      end
      return
    end
  end
end)

-- close buffers with control-w
-- Uses bufdelete.nvim rather than :bd, which closes the window along with the
-- buffer and so leaves neo-tree as the only (full-screen) window.
set("n","<C-W>",function()
  if vim.bo.filetype == "neo-tree" then
    vim.cmd("Neotree close")
  else
    require("bufdelete").bufdelete(0)
  end
end)
vim.keymap.del("n", "<C-W>d")
vim.keymap.del("n", "<C-W><C-D>")

-- open close nvimtree
set("n","<C-L>",":Neotree left toggle<cr>")
set("n","<C-F>",":Telescope file_browser<cr>")

-- open close atlas
set("n","<C-A>",":AtlasToggle<cr>")

-- git blame
set({"v","n"},"<leader>gy","<cmd>GitBlameOpenFileURL<cr>")
set({"v","n"},"<leader>gb","<cmd>GitBlameOpenCommitURL<cr>")

-- find and replace
set("n","<leader>S",":%s/<C-r><C-w>/")

-- center screen on movements
set("n", "n", "nzz")
set("n", "N", "Nzz")
set("n", "*", "*zz")
set("n", "G", "Gzz")

-- run custom function to run testclass under cursor
set("n", "<leader>R", "<cmd>lua RunTestUnderCursor()<cr>")

-- codium
--https://github.com/Exafunction/codeium.vim
set('i', '<C-o>', function () return vim.fn['codeium#Accept']() end, { expr = true })
