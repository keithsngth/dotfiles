local opt = vim.opt

opt.number = true
opt.relativenumber = true -- jump with counts: 5j, 12k
opt.mouse = "a" -- mouse works like VS Code while you learn
opt.clipboard = "unnamedplus" -- yank/paste share the macOS clipboard
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes" -- git and diagnostic signs never shift the text
opt.cursorline = true
opt.splitright = true
opt.splitbelow = true
opt.scrolloff = 8
opt.undofile = true -- undo survives closing the file
-- Tab inserts 4 spaces; indenting (>>, <<) and backspace move by 4
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.updatetime = 250
opt.confirm = true -- ask to save instead of failing on :q
opt.termguicolors = true

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded" },
})

-- Agents in the next herdr pane edit files too: reload them when you come back
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  command = "silent! checktime",
})
