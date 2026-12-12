-- snacks.nvim: lazygit, terminal, notifications and small quality-of-life bits.
-- The file tree is Neo-tree's (plugins/neo-tree.lua), fuzzy finding Telescope's.
return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    bigfile = { enabled = true },
    indent = { enabled = true },
    input = { enabled = true },
    lazygit = { enabled = true },
    notifier = { enabled = true },
    quickfile = { enabled = true },
    terminal = { enabled = true },
  },
  keys = {
    -- git
    { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit (graph, stage, commit)" },
    -- terminal (ctrl-/ toggles a shell split; ctrl-_ is what some terminals send for it)
    { "<c-/>", function() Snacks.terminal() end, desc = "Toggle terminal", mode = { "n", "t" } },
    { "<c-_>", function() Snacks.terminal() end, desc = "which_key_ignore", mode = { "n", "t" } },
  },
}
