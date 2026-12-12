-- Small editing helpers that save keystrokes while you type.
return {
  -- Typing ( [ { " ' adds the closing one; Backspace deletes both.
  -- Tree-sitter keeps it from pairing inside strings and comments.
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = { check_ts = true },
  },

  -- Add, change or delete what surrounds text:
  --   ysiw"   wrap the word in "       ds(   delete the surrounding ( )
  --   cs"'    change " to '            S"    (Visual) wrap the selection in "
  {
    "kylechui/nvim-surround",
    version = "*",
    event = { "BufReadPost", "BufNewFile" },
    opts = {},
  },

  -- Highlights TODO, FIXME, HACK, NOTE, WARN, PERF in comments and finds them.
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next TODO" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous TODO" },
      { "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Find TODOs in project" },
    },
  },
}
