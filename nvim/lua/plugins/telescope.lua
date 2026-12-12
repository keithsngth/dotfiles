-- Telescope: fuzzy finder for files, text, git and LSP (VS Code's cmd-p / cmd-shift-f).
-- Inside the picker: type to filter, ctrl-j/k or arrows to move, enter opens,
-- ctrl-v / ctrl-x open in a vertical / horizontal split, esc closes.
local function builtin(name, opts)
  return function() require("telescope.builtin")[name](opts) end
end

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    { "<leader><space>", builtin("find_files"), desc = "Find file" },
    { "<leader>ff", builtin("find_files", { hidden = true }), desc = "Find file (incl. hidden)" },
    { "<leader>fg", builtin("live_grep"), desc = "Search text in project" },
    { "<leader>fw", builtin("grep_string"), desc = "Search word under cursor", mode = { "n", "x" } },
    { "<leader>fb", builtin("buffers"), desc = "Open files" },
    { "<leader>fr", builtin("oldfiles"), desc = "Recent files" },
    { "<leader>fd", builtin("diagnostics"), desc = "Problems" },
    { "<leader>fk", builtin("keymaps"), desc = "Keymaps" },
    { "<leader>fh", builtin("help_tags"), desc = "Help pages" },
    { "<leader>f/", builtin("current_buffer_fuzzy_find"), desc = "Search in this file" },
    { "<leader>gl", builtin("git_commits"), desc = "Git log" },
    { "<leader>gs", builtin("git_status"), desc = "Git status" },
    { "<leader>gb", builtin("git_branches"), desc = "Git branches" },
    { "gd", builtin("lsp_definitions"), desc = "Go to definition" },
    { "gr", builtin("lsp_references"), nowait = true, desc = "References" },
    { "<leader>ls", builtin("lsp_document_symbols"), desc = "Symbols in file" },
  },
  config = function()
    local actions = require("telescope.actions")
    require("telescope").setup({
      defaults = {
        file_ignore_patterns = { "^.git/", "node_modules/", "__pycache__/", "%.venv/" },
        mappings = {
          i = {
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
            ["<Esc>"] = actions.close,
          },
        },
      },
    })
    require("telescope").load_extension("fzf")
  end,
}
