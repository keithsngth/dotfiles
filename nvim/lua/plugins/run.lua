-- Running Python and SQL interactively (whole-file runs are <leader>rr in config/keymaps.lua).
return {
  -- REPL beside your code: send lines, selections or "# %%" cells, like VS Code's interactive window
  {
    "Vigemus/iron.nvim",
    ft = { "python", "sql" },
    config = function()
      require("iron.core").setup({
        config = {
          scratch_repl = true,
          repl_open_cmd = require("iron.view").split.vertical.botright(0.4),
          repl_definition = {
            python = {
              -- the project's uv env, plus ipython without adding it to the project
              command = { "uv", "run", "--with", "ipython", "ipython", "--no-autoindent" },
              format = require("iron.fts.common").bracketed_paste_python,
              block_dividers = { "# %%", "#%%" },
            },
            sql = {
              command = { "duckdb" },
              block_dividers = { "-- %%" },
            },
          },
        },
        keymaps = {
          toggle_repl = "<leader>rt",
          restart_repl = "<leader>rR",
          send_line = "<leader>rl",
          visual_send = "<leader>rs",
          send_code_block = "<leader>rc",
          send_code_block_and_move = "<leader>rn",
          send_file = "<leader>rf",
          interrupt = "<leader>ri",
          clear = "<leader>rx",
          exit = "<leader>rq",
        },
        ignore_blank_lines = true,
      })
    end,
  },

  -- Database client: connect to DuckDB, SQLite or Postgres, browse tables, run queries
  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      { "tpope/vim-dadbod", lazy = true },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    keys = { { "<leader>D", "<cmd>DBUIToggle<cr>", desc = "Database UI" } },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      -- saved connections may hold passwords, so they live outside the repo
      vim.g.db_ui_save_location = vim.fn.stdpath("data") .. "/db_ui"
    end,
  },

  -- Open .ipynb notebooks as plain Python with "# %%" cells (the cells the REPL
  -- keys above send), and write them back to the notebook on save. Needs the
  -- jupytext CLI (./install.sh nvim). Saving keeps the notebook's existing
  -- outputs but adds none (REPL results stay in the REPL). Notebooks without
  -- a kernelspec in their metadata fail to open.
  {
    "GCBallesteros/jupytext.nvim",
    lazy = false, -- must hook .ipynb reads before the first one opens
    opts = { style = "percent", output_extension = "auto", force_ft = nil },
  },
}
