-- Neo-tree: VS Code-style sidebar file tree, with git status on each file.
-- In the tree: enter/l opens, h closes a folder, a adds (end with / for a folder),
-- d deletes, r renames, m moves, c copies, H shows hidden files, ? lists every key.
return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  lazy = false, -- neo-tree loads itself lazily; this lets `nvim .` open the tree
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    { "<leader>e", "<cmd>Neotree toggle reveal<cr>", desc = "File tree" },
    { "<leader>ge", "<cmd>Neotree float git_status<cr>", desc = "Changed files tree" },
  },
  opts = {
    close_if_last_window = true,
    -- Vim-style: l opens (default is "focus preview"), h closes the folder
    window = { mappings = { l = "open", h = "close_node" } },
    filesystem = {
      follow_current_file = { enabled = true },
      use_libuv_file_watcher = true, -- refresh when files change outside nvim
      hijack_netrw_behavior = "open_current",
      filtered_items = { hide_dotfiles = false, hide_gitignored = true },
    },
  },
}
