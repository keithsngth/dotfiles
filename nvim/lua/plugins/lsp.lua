-- Language intelligence: syntax trees, language servers, completion, formatting.
return {
  -- Syntax highlighting and indentation from real parse trees.
  -- The main branch needs the tree-sitter CLI (installed by ./install.sh nvim).
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "python", "sql", "lua", "bash", "json", "yaml", "toml",
        "markdown", "markdown_inline", "vim", "vimdoc",
      })
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  -- Mason downloads language servers; mason-lspconfig enables the installed ones.
  -- basedpyright comes from `uv tool install` (./install.sh nvim) because Mason's
  -- installer needs a newer python3 than macOS ships; mason-lspconfig only
  -- auto-enables Mason packages, so it is enabled by hand below.
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = { ensure_installed = { "ruff", "lua_ls" } },
    config = function(_, opts)
      vim.lsp.config("basedpyright", {
        settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
        -- Use the project's uv virtualenv when there is one
        before_init = function(_, config)
          local python = (config.root_dir or vim.fn.getcwd()) .. "/.venv/bin/python"
          if vim.uv.fs_stat(python) then
            config.settings.python = vim.tbl_extend("force", config.settings.python or {}, { pythonPath = python })
          end
        end,
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "ruff" then
            client.server_capabilities.hoverProvider = false -- leave hover to basedpyright
          end
          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map("<leader>la", vim.lsp.buf.code_action, "Code action / quick fix")
          map("<leader>lr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ld", vim.diagnostic.open_float, "Show problem on this line")
        end,
      })

      vim.lsp.enable("basedpyright")
      require("mason-lspconfig").setup(opts)
    end,
  },

  -- Teaches lua_ls about the nvim API while you edit this config
  { "folke/lazydev.nvim", ft = "lua", opts = {} },

  -- Completion popup; Tab accepts like VS Code
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    opts = {
      keymap = { preset = "super-tab" },
      completion = { documentation = { auto_show = true } },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
        per_filetype = { sql = { "dadbod", "snippets", "buffer" } },
        providers = {
          dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
        },
      },
    },
  },

  -- Format on save (ruff for Python, the language server elsewhere)
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      { "<leader>lf", function() require("conform").format({ lsp_format = "fallback" }) end, desc = "Format file" },
    },
    opts = {
      formatters_by_ft = { python = { "ruff_organize_imports", "ruff_format" } },
      format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
    },
  },

  -- Linters that aren't language servers: sqlfluff for SQL. (Python is linted
  -- by the ruff language server above, which reads the project's pyproject.toml.)
  -- sqlfluff reads the file on stdin, so it runs from the project root to find
  -- the project's .sqlfluff or [tool.sqlfluff] in pyproject.toml.
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      local lint = require("lint")
      lint.linters_by_ft = { sql = { "sqlfluff" } }

      local markers = { ".sqlfluff", "pyproject.toml", "setup.cfg", "tox.ini", ".git" }
      local function root(buf)
        return vim.fs.root(buf, markers) or vim.fn.getcwd()
      end
      -- FileType, not BufReadPost: on open, the filetype isn't set until after
      -- BufReadPost, and try_lint picks linters by filetype. (FileType still
      -- fires for the buffer that loaded this plugin.)
      vim.api.nvim_create_autocmd({ "FileType", "BufWritePost", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("lint", { clear = true }),
        callback = function(args)
          lint.try_lint(nil, { cwd = root(args.buf) })
        end,
      })
    end,
  },
}
