local map = vim.keymap.set

-- VS Code habits
map({ "n", "i", "v" }, "<C-s>", "<cmd>write<cr><esc>", { desc = "Save file" })
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Move between nvim splits (herdr uses cmd-alt-h/j/k/l for its own panes)
map("n", "<C-h>", "<C-w>h", { desc = "Go to left split" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower split" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper split" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right split" })

-- Open files act like tabs
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Previous file" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next file" })
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Close file" })

-- Leave a terminal split's insert mode
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Terminal normal mode" })

-- Run the current file in a terminal split
map("n", "<leader>rr", function()
  vim.cmd.write()
  local file = vim.fn.expand("%:p")
  local runners = {
    python = { "uv", "run", file },
    sql = { "duckdb", "-f", file }, -- in-memory DuckDB; use the REPL or DBUI for a database file
    sh = { "bash", file },
  }
  local cmd = runners[vim.bo.filetype]
  if not cmd then
    return vim.notify("No runner for filetype " .. vim.bo.filetype, vim.log.levels.WARN)
  end
  Snacks.terminal.open(cmd, { auto_close = false })
end, { desc = "Run file" })
